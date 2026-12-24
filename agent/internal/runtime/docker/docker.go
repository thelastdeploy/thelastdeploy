// agent/internal/runtime/docker/docker.go
package docker

import (
	"bytes"
	"context"
	"fmt"
	"os"
	"os/exec"
	"strings"

	"github.com/thelastdeploy/agent/internal/runtime"
)

const (
	TLDNetworkName  = "tld-net"
	TLDMirrorName   = "tld-registry-mirror"
	TLDMirrorVolume = "tld-registry-cache"
	TLDMirrorImage  = "registry:2"
	TLDMirrorURL    = "http://tld-registry-mirror:5000"
)

type DockerEngine struct{}

func New() *DockerEngine {
	return &DockerEngine{}
}

func (d *DockerEngine) Name() string {
	return "docker"
}

func (d *DockerEngine) IsAvailable(ctx context.Context) error {
	cmd := exec.CommandContext(ctx, "docker", "info")
	if err := cmd.Run(); err != nil {
		return fmt.Errorf("Docker is not available.\n  Please make sure the Docker daemon is running and try again.")
	}
	return nil
}

func (d *DockerEngine) Pull(ctx context.Context, image string) error {
	cmd := exec.CommandContext(ctx, "docker", "pull", image)
	cmd.Stdout = os.Stdout
	cmd.Stderr = os.Stderr
	return cmd.Run()
}

// PullQuiet pulls an image without writing to stdout/stderr (used for background pre-pulls).
func (d *DockerEngine) PullQuiet(ctx context.Context, image string) error {
	cmd := exec.CommandContext(ctx, "docker", "pull", "-q", image)
	return cmd.Run()
}

func (d *DockerEngine) ImageExists(ctx context.Context, image string) (bool, error) {
	cmd := exec.CommandContext(ctx, "docker", "image", "inspect", image)
	if err := cmd.Run(); err != nil {
		return false, nil
	}
	return true, nil
}

// IsMirrorRunning checks whether the local pull-through registry mirror container is running.
func (d *DockerEngine) IsMirrorRunning(ctx context.Context) bool {
	cmd := exec.CommandContext(ctx, "docker", "inspect", "-f", "{{.State.Running}}", TLDMirrorName)
	out, err := cmd.Output()
	return err == nil && strings.TrimSpace(string(out)) == "true"
}

func (d *DockerEngine) networkExists(ctx context.Context, name string) bool {
	return exec.CommandContext(ctx, "docker", "network", "inspect", name).Run() == nil
}

// EnsureRegistryMirror starts the local pull-through registry mirror and shared bridge network if not already running.
func (d *DockerEngine) EnsureRegistryMirror(ctx context.Context) bool {
	if !d.networkExists(ctx, TLDNetworkName) {
		if out, err := exec.CommandContext(ctx, "docker", "network", "create", TLDNetworkName).CombinedOutput(); err != nil {
			fmt.Fprintf(os.Stderr, "  [warn] failed to create %s network (continuing without mirror): %v %s\n", TLDNetworkName, err, strings.TrimSpace(string(out)))
			return false
		}
	}

	if d.IsMirrorRunning(ctx) {
		return true
	}

	if exec.CommandContext(ctx, "docker", "volume", "inspect", TLDMirrorVolume).Run() != nil {
		if out, err := exec.CommandContext(ctx, "docker", "volume", "create", TLDMirrorVolume).CombinedOutput(); err != nil {
			fmt.Fprintf(os.Stderr, "  [warn] failed to create %s volume (continuing without mirror): %v %s\n", TLDMirrorVolume, err, strings.TrimSpace(string(out)))
			return false
		}
	}

	_ = exec.CommandContext(ctx, "docker", "rm", "-f", TLDMirrorName).Run()

	runArgs := []string{
		"run", "-d",
		"--name", TLDMirrorName,
		"--restart", "unless-stopped",
		"--network", TLDNetworkName,
		"-v", TLDMirrorVolume + ":/var/lib/registry",
		"-e", "REGISTRY_PROXY_REMOTEURL=https://registry-1.docker.io",
		"-e", "REGISTRY_STORAGE_DELETE_ENABLED=true",
	}
	if user := os.Getenv("TLD_DOCKER_USERNAME"); user != "" {
		runArgs = append(runArgs, "-e", "REGISTRY_PROXY_USERNAME="+user)
	}
	if pass := os.Getenv("TLD_DOCKER_PASSWORD"); pass != "" {
		runArgs = append(runArgs, "-e", "REGISTRY_PROXY_PASSWORD="+pass)
	}
	runArgs = append(runArgs, TLDMirrorImage)

	if out, err := exec.CommandContext(ctx, "docker", runArgs...).CombinedOutput(); err != nil {
		fmt.Fprintf(os.Stderr, "  [warn] failed to start %s (continuing without mirror): %v %s\n", TLDMirrorName, err, strings.TrimSpace(string(out)))
		return false
	}
	return true
}

func (d *DockerEngine) Create(ctx context.Context, spec *runtime.InstanceSpec) (string, error) {
	if err := d.IsAvailable(ctx); err != nil {
		return "", err
	}

	// Remove existing container with same name if stale
	_ = d.Destroy(ctx, spec.InstanceID)

	mirrorActive := d.EnsureRegistryMirror(ctx)

	args := []string{
		"run", "-d",
		"--name", spec.InstanceID,
		"--add-host=host.docker.internal:host-gateway",
		"--rm",
	}
	if mirrorActive || d.networkExists(ctx, TLDNetworkName) {
		args = append(args, "--network", TLDNetworkName)
	}

	if spec.WorkspaceDir != "" {
		args = append(args, "-w", spec.WorkspaceDir)
	}

	for _, port := range spec.Ports {
		args = append(args, "-p", port)
	}

	for _, cap := range spec.Capabilities {
		args = append(args, "--cap-add", cap)
	}

	for k, v := range spec.EnvironmentVars {
		args = append(args, "-e", fmt.Sprintf("%s=%s", k, v))
	}

	if spec.RequiresPrivileged || spec.RequiresSystemd {
		args = append(args, "--privileged")
	}

	if strings.Contains(spec.Image, "dind") {
		args = append(args, "-v", "/var/lib/docker", "-v", "/var/lib/containerd")
	}

	if spec.RequiresSystemd {
		args = append(args,
			"--cgroupns=host",
			"-v", "/sys/fs/cgroup:/sys/fs/cgroup:rw",
			"--tmpfs", "/run:rw,nosuid,nodev",
			"--tmpfs", "/run/lock",
		)
		args = append(args, spec.Image, "/sbin/init")
	} else {
		args = append(args, spec.Image, "sleep", "infinity")
	}

	cmd := exec.CommandContext(ctx, "docker", args...)
	out, err := cmd.CombinedOutput()
	if err != nil {
		return "", fmt.Errorf("failed to create Docker container: %w\n%s", err, strings.TrimSpace(string(out)))
	}

	return spec.InstanceID, nil
}

func (d *DockerEngine) Exec(ctx context.Context, instanceID string, command []string) (runtime.ExecResult, error) {
	args := append([]string{"exec", instanceID}, command...)
	cmd := exec.CommandContext(ctx, "docker", args...)

	var stdout, stderr bytes.Buffer
	cmd.Stdout = &stdout
	cmd.Stderr = &stderr

	err := cmd.Run()
	exitCode := 0
	if err != nil {
		if exitErr, ok := err.(*exec.ExitError); ok {
			exitCode = exitErr.ExitCode()
		} else {
			return runtime.ExecResult{}, fmt.Errorf("docker exec failed: %w", err)
		}
	}

	return runtime.ExecResult{
		ExitCode: exitCode,
		Stdout:   strings.TrimSpace(stdout.String()),
		Stderr:   strings.TrimSpace(stderr.String()),
	}, nil
}

func (d *DockerEngine) Attach(ctx context.Context, instanceID string) error {
	cmd := exec.CommandContext(ctx, "docker", "exec", "-it", "-w", "/workspace", instanceID, "/bin/bash")
	cmd.Stdin = os.Stdin
	cmd.Stdout = os.Stdout
	cmd.Stderr = os.Stderr
	return cmd.Run()
}

func (d *DockerEngine) Destroy(ctx context.Context, instanceID string) error {
	if instanceID == "" {
		return nil
	}
	cmd := exec.CommandContext(ctx, "docker", "rm", "-v", "-f", instanceID)
	out, err := cmd.CombinedOutput()
	if err != nil {
		outStr := string(out)
		if strings.Contains(outStr, "No such container") || strings.Contains(outStr, "not found") {
			return nil
		}
		return fmt.Errorf("docker rm failed: %w\n%s", err, strings.TrimSpace(outStr))
	}
	return nil
}

func (d *DockerEngine) CopyFileToInstance(ctx context.Context, instanceID string, hostPath string, instancePath string) error {
	cmd := exec.CommandContext(ctx, "docker", "cp", hostPath, fmt.Sprintf("%s:%s", instanceID, instancePath))
	out, err := cmd.CombinedOutput()
	if err != nil {
		return fmt.Errorf("docker cp failed: %w\n%s", err, strings.TrimSpace(string(out)))
	}
	return nil
}
