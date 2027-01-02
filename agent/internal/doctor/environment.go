package doctor

import (
	"context"
	"fmt"
	"net/http"
	"os"
	"os/exec"
	"strconv"
	"strings"
	"time"

	"github.com/thelastdeploy/agent/internal/runtime/docker"
)

func probe(name string, args ...string) (string, error) {
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	out, err := exec.CommandContext(ctx, name, args...).Output()
	return strings.TrimSpace(string(out)), err
}

func mirrorChecks(run func(string, ...string) (string, error)) []checkResult {
	const mirror = docker.TLDMirrorName
	const dns = docker.TLDNetworkName + " DNS"
	ip, err := run("docker", "inspect", "-f", "{{with index .NetworkSettings.Networks \""+docker.TLDNetworkName+"\"}}{{.IPAddress}}{{end}}", mirror)
	if err != nil || ip == "" {
		return []checkResult{warn(mirror, "unavailable on "+docker.TLDNetworkName, "Check Docker and run 'tld start' to initialize the mirror."), warn(dns, "skipped", "Retry after the mirror joins "+docker.TLDNetworkName+".")}
	}
	health := ok(mirror, "registry responding")
	if _, err := run("docker", "exec", mirror, "wget", "-qO-", "http://127.0.0.1:5000/v2/"); err != nil {
		health = warn(mirror, "registry probe failed", "Check 'docker logs "+mirror+"' and confirm wget is available.")
	}
	resolution := ok(dns, "ghcr.io resolves from the mirror")
	if _, err := run("docker", "exec", mirror, "nslookup", "ghcr.io"); err != nil {
		resolution = warn(dns, "could not verify ghcr.io resolution", "Check Docker DNS settings and retry 'docker exec "+mirror+" nslookup ghcr.io'.")
	}
	return []checkResult{health, resolution}
}

func checkRegistry(label, url string) checkResult {
	client := http.Client{Timeout: 5 * time.Second, CheckRedirect: func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse }}
	resp, err := client.Get(url)
	hint := "Check network access and proxy settings for " + url
	if err != nil {
		return warn(label, "unreachable", hint)
	}
	defer resp.Body.Close()
	// Registry V2 endpoints normally challenge unauthenticated clients.
	if resp.StatusCode == http.StatusOK || resp.StatusCode == http.StatusUnauthorized {
		return ok(label, "reachable")
	}
	return warn(label, resp.Status, hint)
}

func checkDisk() checkResult {
	home, err := os.UserHomeDir()
	if err != nil {
		return warn("Disk space", "home directory unavailable", "Check your home directory settings.")
	}
	out, err := probe("df", "-Pk", home)
	if err == nil {
		return diskResult(out)
	}
	return warn("Disk space", "could not check free space", "Check free space on your home volume manually.")
}

func diskResult(out string) checkResult {
	const label = "Disk space (home)"
	_, row, _ := strings.Cut(out, "\n")
	fields := strings.Fields(row)
	if len(fields) >= 4 {
		kb, err := strconv.ParseInt(fields[3], 10, 64)
		if err == nil {
			detail := fmt.Sprintf("%.1f GiB free", float64(kb)/(1024*1024))
			if kb < 5*1024*1024 {
				return warn(label, detail, "Free at least 5 GiB before downloading lab images.")
			}
			return ok(label, detail)
		}
	}
	return warn(label, "unexpected df output", "Check free space with 'df -h'.")
}
