// internal/lab/runner.go
package lab

import (
	"context"
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"time"

	"github.com/thelastdeploy/agent/internal/cache"
	"github.com/thelastdeploy/agent/internal/config"
	"github.com/thelastdeploy/agent/internal/environment"
	"github.com/thelastdeploy/agent/internal/runtime/docker"
)

// Start sets up the lab environment in a disposable container.
func Start(lab *cache.Lab) error {
	ctx := context.Background()

	if SessionExists() {
		existing, _ := ReadSession()
		if existing != nil {
			eng := docker.New()
			res, err := eng.Exec(ctx, existing.ContainerID, []string{"echo", "ok"})
			if err == nil && res.ExitCode == 0 {
				return fmt.Errorf("lab '%s' is already running — run 'tld attach' to enter or 'tld stop' to destroy", existing.LabID)
			}
			// Stale session — clean up gracefully
			_ = ClearSession()
		}
	}

	fmt.Printf("\n╔══════════════════════════════════════════════╗\n")
	fmt.Printf("║  The Last Deploy — Starting: %-16s║\n", truncate(lab.Title, 16))
	fmt.Printf("╚══════════════════════════════════════════════╝\n\n")

	eng := docker.New()
	if err := eng.IsAvailable(ctx); err != nil {
		return err
	}

	instanceSpec := environment.ResolveInstanceSpec(lab.ID, lab.Environment)
	if instanceSpec.EnvironmentVars == nil {
		instanceSpec.EnvironmentVars = make(map[string]string)
	}
	instanceSpec.EnvironmentVars["TLD_IN_CONTAINER"] = "1"
	instanceSpec.EnvironmentVars["DEBIAN_FRONTEND"] = "noninteractive"

	fmt.Printf("Checking lab environment image (%s)...\n", instanceSpec.Image)
	if exists, _ := eng.ImageExists(ctx, instanceSpec.Image); exists {
		fmt.Printf("  ✓ Using local image %s\n", instanceSpec.Image)
	} else {
		if err := eng.Pull(ctx, instanceSpec.Image); err != nil {
			fmt.Fprintf(os.Stderr, "  [warn] failed to pull image %s: %v\n", instanceSpec.Image, err)
		}
	}

	fmt.Printf("Provisioning disposable container environment (%s)...\n", instanceSpec.Image)
	containerID, err := eng.Create(ctx, instanceSpec)
	if err != nil {
		return fmt.Errorf("failed to create environment: %w", err)
	}

	if instanceSpec.RequiresSystemd {
		fmt.Println("  Waiting for container init services...")
		for i := 0; i < 20; i++ {
			time.Sleep(300 * time.Millisecond)
			res, err := eng.Exec(ctx, containerID, []string{"systemctl", "is-system-running"})
			if err == nil && (res.Stdout == "running" || res.Stdout == "degraded") {
				break
			}
		}

		// Initialize user runtime directory and root-user-session systemd service for root user session support
		initUserSystemd := "printf '[Unit]\\nDescription=User Manager for UID 0\\nAfter=dbus.service\\n\\n[Service]\\nUser=root\\nEnvironment=XDG_RUNTIME_DIR=/run/user/0\\nExecStartPre=/bin/mkdir -p /run/user/0\\nExecStartPre=/bin/chmod 700 /run/user/0\\nExecStart=/usr/lib/systemd/systemd --user\\nRestart=always\\n\\n[Install]\\nWantedBy=multi-user.target\\n' > /etc/systemd/system/root-user-session.service && " +
			"systemctl daemon-reload && systemctl enable --now root-user-session.service && " +
			"grep -q XDG_RUNTIME_DIR /etc/environment 2>/dev/null || echo 'XDG_RUNTIME_DIR=/run/user/0' >> /etc/environment; " +
			"grep -q XDG_RUNTIME_DIR /root/.bashrc 2>/dev/null || echo 'export XDG_RUNTIME_DIR=/run/user/0' >> /root/.bashrc; " +
			"sleep 0.5"
		_, _ = eng.Exec(ctx, containerID, []string{"/bin/bash", "-c", initUserSystemd})
	}

	// Ensure sudo wrapper exists for root container execution
	_, _ = eng.Exec(ctx, containerID, []string{"/bin/bash", "-c", "echo '#!/bin/sh\nexec \"$@\"' > /usr/local/bin/sudo && chmod +x /usr/local/bin/sudo"})

	// Configure inner container runtime to use local pull-through registry mirror if running
	configureRegistryMirror(ctx, eng, containerID, instanceSpec.Image, lab)

	// If running Kubernetes profile, wait for cluster readiness before proceeding
	if strings.Contains(instanceSpec.Image, "kind") || (lab.Environment != nil && lab.Environment.Profile == "tld-kind") {
		fmt.Println("  Waiting for Kubernetes cluster readiness...")
		for i := 0; i < 90; i++ {
			time.Sleep(1 * time.Second)
			res, err := eng.Exec(ctx, containerID, []string{"/bin/bash", "-c", "test -f /run/tld/k8s-ready || test -f /run/tld-k8s-ready || (kubectl get serviceaccount default &>/dev/null && kubectl get nodes 2>/dev/null | grep -q ' Ready')"})
			if err == nil && res.ExitCode == 0 {
				fmt.Println("  ✓ Kubernetes cluster is ready")
				break
			}
		}
	}

	// Inject in-container tld binary, config, validator, and active session
	injectInContainerTLD(ctx, eng, containerID, lab)

	// Stage starter files into /workspace inside the container
	stageLabWorkspace(ctx, eng, containerID, lab)

	// Prepare environment packages if needed
	if lab.Environment != nil && len(lab.Environment.Packages) > 0 {
		fmt.Printf("  Installing required lab packages (%s)...\n", fmt.Sprint(lab.Environment.Packages))
		_, _ = eng.Exec(ctx, containerID, []string{"/bin/bash", "-c", "DEBIAN_FRONTEND=noninteractive apt-get update -qq"})
		pkgList := strings.Join(lab.Environment.Packages, " ")
		installCmd := []string{"/bin/bash", "-c", "DEBIAN_FRONTEND=noninteractive apt-get install -y -qq " + pkgList}
		if res, err := eng.Exec(ctx, containerID, installCmd); err != nil || res.ExitCode != 0 {
			fmt.Fprintf(os.Stderr, "  warn: package installation notice: %s %s\n", res.Stdout, res.Stderr)
		}
	}

	// 1. Run module shared baseline commands INSIDE container (in /workspace)
	if len(lab.ModuleSharedSeed) > 0 {
		fmt.Println("Applying module environment baseline inside container...")
		for _, cmdStr := range lab.ModuleSharedSeed {
			res, err := eng.Exec(ctx, containerID, []string{"/bin/bash", "-c", "export XDG_RUNTIME_DIR=/run/user/0; cd /workspace && " + cmdStr})
			if err != nil || res.ExitCode != 0 {
				fmt.Fprintf(os.Stderr, "  warn: shared seed command exited with code %d: %s\n", res.ExitCode, res.Stderr)
			}
		}
		fmt.Println()
	}

	// 2. Run scenario seed commands INSIDE container (in /workspace)
	if len(lab.SeedCommands) > 0 {
		fmt.Println("Applying lab scenario broken state inside container...")
		for _, cmdStr := range lab.SeedCommands {
			res, err := eng.Exec(ctx, containerID, []string{"/bin/bash", "-c", "export XDG_RUNTIME_DIR=/run/user/0; cd /workspace && " + cmdStr})
			if err != nil || res.ExitCode != 0 {
				fmt.Fprintf(os.Stderr, "  warn: seed command exited with code %d: %s\n", res.ExitCode, res.Stderr)
			}
		}
		fmt.Println()
	}

	envProfile := "tld-ubuntu"
	if lab.Environment != nil && lab.Environment.Profile != "" {
		envProfile = lab.Environment.Profile
	}

	session := &Session{
		LabID:              lab.ID,
		ModuleID:           lab.ModuleID,
		SectionID:          lab.SectionID,
		StartedAt:          time.Now(),
		ValidatorPath:      lab.ValidatorPath,
		EnvironmentProfile: envProfile,
		ContainerID:        containerID,
	}

	if err := WriteSession(session); err != nil {
		_ = eng.Destroy(ctx, containerID)
		return fmt.Errorf("write session: %w", err)
	}

	printLab(lab)

	if os.Getenv("TLD_NON_INTERACTIVE") == "1" {
		fmt.Printf("Non-interactive lab start complete. Container ID: %s\n", containerID)
		return nil
	}

	fmt.Println("Entering interactive lab container shell...")
	fmt.Println("-> Run 'tld check' inside this shell whenever you are ready to validate.")
	fmt.Println("-> Run 'tld stop' when you are done.")

	_ = eng.Attach(ctx, containerID)

	// Check if user ran 'tld stop' inside the container
	chkRes, chkErr := eng.Exec(ctx, containerID, []string{"test", "-f", "/tld/stopped"})
	if chkErr == nil && chkRes.ExitCode == 0 {
		return Stop()
	}
	return nil
}

func injectInContainerTLD(ctx context.Context, eng *docker.DockerEngine, containerID string, l *cache.Lab) {
	// 1. Ensure required base directories exist
	_, _ = eng.Exec(ctx, containerID, []string{"mkdir", "-p", "/usr/local/bin", "/tld", "/root/.tld"})

	// 2. Inject host tld binary
	if hostExe, err := os.Executable(); err == nil {
		if resolved, err := filepath.EvalSymlinks(hostExe); err == nil {
			hostExe = resolved
		}
		if err := eng.CopyFileToInstance(ctx, containerID, hostExe, "/usr/local/bin/tld"); err == nil {
			_, _ = eng.Exec(ctx, containerID, []string{"chmod", "+x", "/usr/local/bin/tld"})
		}
	}

	// 3. Pre-stage validator script
	targetScript := "/tld/validator.sh"
	if strings.HasSuffix(l.ValidatorPath, ".py") {
		targetScript = "/tld/validator.py"
	}
	if err := eng.CopyFileToInstance(ctx, containerID, l.ValidatorPath, targetScript); err == nil {
		_, _ = eng.Exec(ctx, containerID, []string{"chmod", "+x", targetScript})
	}

	// 4. Inject config and device.key
	if cfg, err := config.Load(); err == nil {
		containerAPIBaseURL := cfg.APIBaseURL
		if strings.Contains(containerAPIBaseURL, "localhost") || strings.Contains(containerAPIBaseURL, "127.0.0.1") {
			containerAPIBaseURL = strings.Replace(containerAPIBaseURL, "localhost", "host.docker.internal", 1)
			containerAPIBaseURL = strings.Replace(containerAPIBaseURL, "127.0.0.1", "host.docker.internal", 1)
		}
		containerCfg := fmt.Sprintf("# In-container TLD config\nenvironment: %s\napi_base_url: %s\ndevice_key_path: /root/.tld/device.key\nchallenges_dir: /tld/challenges\nauth_token: %s\nusername: %s\nactive_org: %s\n",
			cfg.Environment, containerAPIBaseURL, cfg.AuthToken, cfg.Username, cfg.ActiveOrgSlug())

		if tmpCfgFile, err := os.CreateTemp("", "tld-cfg-*.yaml"); err == nil {
			tmpCfgPath := tmpCfgFile.Name()
			_, _ = tmpCfgFile.WriteString(containerCfg)
			_ = tmpCfgFile.Close()
			_ = eng.CopyFileToInstance(ctx, containerID, tmpCfgPath, "/root/.tld/config.yaml")
			_ = os.Remove(tmpCfgPath)
		}

		if _, err := os.Stat(cfg.DeviceKeyPath); err == nil {
			_ = eng.CopyFileToInstance(ctx, containerID, cfg.DeviceKeyPath, "/root/.tld/device.key")
		}
	}

	// 5. In-container active session
	envProfile := "tld-ubuntu"
	if l.Environment != nil && l.Environment.Profile != "" {
		envProfile = l.Environment.Profile
	}
	containerSession := &Session{
		LabID:              l.ID,
		ModuleID:           l.ModuleID,
		SectionID:          l.SectionID,
		StartedAt:          time.Now(),
		ValidatorPath:      targetScript,
		EnvironmentProfile: envProfile,
		ContainerID:        containerID,
	}
	if tmpSessData, err := json.MarshalIndent(containerSession, "", "  "); err == nil {
		if tmpSessFile, err := os.CreateTemp("", "tld-sess-*.json"); err == nil {
			tmpSessPath := tmpSessFile.Name()
			_, _ = tmpSessFile.Write(tmpSessData)
			_ = tmpSessFile.Close()
			_ = eng.CopyFileToInstance(ctx, containerID, tmpSessPath, "/root/.tld/session.json")
			_ = os.Remove(tmpSessPath)
		}
	}

	// 6. Mirror config/session into .tld-dev and ensure non-root users have access
	_, _ = eng.Exec(ctx, containerID, []string{"/bin/bash", "-c", "rm -rf /root/.tld-dev && cp -r /root/.tld /root/.tld-dev"})
	_, _ = eng.Exec(ctx, containerID, []string{"/bin/bash", "-c", "if [ -d /home/ubuntu ]; then cp -r /root/.tld /home/ubuntu/.tld && cp -r /root/.tld /home/ubuntu/.tld-dev && chown -R ubuntu:ubuntu /home/ubuntu/.tld /home/ubuntu/.tld-dev; fi"})

	// 7. Inject CA certificates if available on host so outbound HTTPS functions cleanly
	if _, err := os.Stat("/etc/ssl/certs/ca-certificates.crt"); err == nil {
		_, _ = eng.Exec(ctx, containerID, []string{"mkdir", "-p", "/etc/ssl/certs"})
		_ = eng.CopyFileToInstance(ctx, containerID, "/etc/ssl/certs/ca-certificates.crt", "/etc/ssl/certs/ca-certificates.crt")
	}
}

// stageLabWorkspace copies all challenge starter files from the host lab directory into /workspace inside the container.
func stageLabWorkspace(ctx context.Context, eng *docker.DockerEngine, containerID string, l *cache.Lab) {
	// 1. Ensure /workspace exists inside container
	_, _ = eng.Exec(ctx, containerID, []string{"mkdir", "-p", "/workspace"})

	// 2. If lab directory is known, copy starter files
	if l.LabDir == "" {
		return
	}

	entries, err := os.ReadDir(l.LabDir)
	if err != nil {
		return
	}

	for _, entry := range entries {
		name := entry.Name()
		// Skip CLI metadata and validator files
		if name == "lab.yaml" || name == "lab.json" ||
			name == "validator.sh" || name == "validator.py" ||
			name == "cleanup.sh" || name == ".DS_Store" {
			continue
		}

		srcPath := filepath.Join(l.LabDir, name)
		_ = eng.CopyFileToInstance(ctx, containerID, srcPath, "/workspace/"+name)
	}

	// 3. Ensure non-root container users can read/write to workspace
	_, _ = eng.Exec(ctx, containerID, []string{"/bin/bash", "-c", "if [ -d /home/ubuntu ]; then chown -R ubuntu:ubuntu /workspace; fi; chmod -R 777 /workspace"})
}

// Attach connects the terminal to the active lab container shell.
func Attach() error {
	session, err := ReadSession()
	if err != nil {
		return err
	}
	ctx := context.Background()
	eng := docker.New()
	if err := eng.IsAvailable(ctx); err != nil {
		return err
	}
	fmt.Printf("Re-attaching to active lab container (%s)...\n\n", session.LabID)
	attachErr := eng.Attach(ctx, session.ContainerID)
	chkRes, chkErr := eng.Exec(ctx, session.ContainerID, []string{"test", "-f", "/tld/stopped"})
	if chkErr == nil && chkRes.ExitCode == 0 {
		return Stop()
	}
	return attachErr
}

// Stop tears down the lab container environment and clears the session.
func Stop() error {
	session, err := ReadSession()
	if err != nil {
		return err
	}

	fmt.Printf("Stopping lab: %s\n", session.LabID)
	elapsed := time.Since(session.StartedAt).Round(time.Second)
	fmt.Printf("Session duration: %s\n\n", elapsed)

	ctx := context.Background()
	eng := docker.New()

	fmt.Printf("Destroying disposable container (%s)...\n", shortID(session.ContainerID))
	if err := eng.Destroy(ctx, session.ContainerID); err != nil {
		fmt.Fprintf(os.Stderr, "warn: destroy container: %v\n", err)
	}

	if err := ClearSession(); err != nil {
		return fmt.Errorf("clear session: %w", err)
	}

	fmt.Println("✓ Lab stopped. Environment cleaned up.")
	return nil
}

func printLab(lab *cache.Lab) {
	fmt.Printf("Lab:      %s\n", lab.Title)
	fmt.Printf("   ID:          %s\n", lab.ID)
	fmt.Printf("   Module:      %s\n", lab.ModuleID)
	fmt.Printf("   Section:     %s\n", lab.SectionID)
	fmt.Printf("   XP reward:   %d\n", lab.XP)
	fmt.Printf("   Est. time:   ~%d minutes\n\n", lab.EstimatedMins)
	fmt.Printf("──────────────────────────────────────────────\n")
	fmt.Printf("When you're done, run:  tld check\n")
	fmt.Printf("To re-enter shell:      tld attach\n")
	fmt.Printf("To stop the lab:        tld stop\n")
	fmt.Printf("──────────────────────────────────────────────\n\n")
}

func truncate(s string, max int) string {
	if len(s) <= max {
		return s
	}
	return s[:max-1] + "…"
}

func shortID(id string) string {
	if len(id) > 12 {
		return id[:12]
	}
	return id
}

func configureRegistryMirror(ctx context.Context, eng *docker.DockerEngine, containerID, image string, lab *cache.Lab) {
	if !eng.IsMirrorRunning(ctx) {
		return
	}

	profile := ""
	if lab != nil && lab.Environment != nil {
		profile = lab.Environment.Profile
	}

	if strings.Contains(image, "dind") || profile == "tld-dind" {
		script := fmt.Sprintf(`python3 - <<'PY'
import json, os
p = "/etc/docker/daemon.json"
os.makedirs("/etc/docker", exist_ok=True)
data = {}
if os.path.exists(p):
    try:
        with open(p) as f:
            data = json.load(f)
    except Exception:
        data = {}
mirrors = data.get("registry-mirrors", [])
if "%s" not in mirrors:
    mirrors.insert(0, "%s")
data["registry-mirrors"] = mirrors
with open(p, "w") as f:
    json.dump(data, f, indent=2)
PY
systemctl restart docker || service docker restart || true
for i in $(seq 1 30); do
    docker info >/dev/null 2>&1 && break
    sleep 0.5
done`, docker.TLDMirrorURL, docker.TLDMirrorURL)
		_, _ = eng.Exec(ctx, containerID, []string{"/bin/bash", "-c", script})
		return
	}

	if strings.Contains(image, "kind") || profile == "tld-kind" {
		script := fmt.Sprintf(`mkdir -p /etc/rancher/k3s
cat <<'EOF' > /etc/rancher/k3s/registries.yaml
mirrors:
  "docker.io":
    endpoint:
      - "%s"
EOF
systemctl restart k3s 2>/dev/null || true`, docker.TLDMirrorURL)
		_, _ = eng.Exec(ctx, containerID, []string{"/bin/bash", "-c", script})
	}
}
