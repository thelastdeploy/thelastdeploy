// agent/internal/api/workspace.go
package api

import (
	"fmt"
	"strings"
	"time"

	"github.com/thelastdeploy/agent/internal/config"
)

// OrganizationItem represents a workspace returned by GET /organizations.
type OrganizationItem struct {
	ID          int      `json:"id"`
	Name        string   `json:"name"`
	Slug        string   `json:"slug"`
	Type        string   `json:"type"`
	IsPlatform  bool     `json:"is_platform"`
	Roles       []string `json:"roles"`
	Permissions []string `json:"permissions"`
	TotalXP     int      `json:"total_xp"`
}

// HasPermission reports whether the organization membership grants perm.
func HasPermission(org *OrganizationItem, perm string) bool {
	if org == nil {
		return false
	}
	for _, p := range org.Permissions {
		if p == perm {
			return true
		}
	}
	return false
}

// ListOrganizations fetches all workspaces the authenticated user belongs to.
func ListOrganizations(cfg *config.Config) ([]OrganizationItem, error) {
	return ListOrganizationsWithTimeout(cfg, 10*time.Second)
}

// ListOrganizationsWithTimeout fetches all workspaces with a custom HTTP timeout.
func ListOrganizationsWithTimeout(cfg *config.Config, timeout time.Duration) ([]OrganizationItem, error) {
	if cfg == nil || cfg.AuthToken == "" {
		return nil, fmt.Errorf("not authenticated")
	}
	client := NewClient(cfg, timeout)
	var orgs []OrganizationItem
	code, body, err := client.GetJSON("/organizations", &orgs)
	if err != nil {
		return nil, fmt.Errorf("could not reach API at %s: %w", cfg.APIBaseURL, err)
	}
	if code != 200 {
		return nil, fmt.Errorf("failed to fetch workspaces (HTTP %d): %s", code, strings.TrimSpace(string(body)))
	}
	return orgs, nil
}

// ResolveActiveWorkspace returns the OrganizationItem matching cfg.ActiveOrgSlug().
func ResolveActiveWorkspace(cfg *config.Config) (*OrganizationItem, error) {
	return ResolveActiveWorkspaceWithTimeout(cfg, 10*time.Second)
}

// ResolveActiveWorkspaceWithTimeout resolves the active workspace with a custom HTTP timeout.
func ResolveActiveWorkspaceWithTimeout(cfg *config.Config, timeout time.Duration) (*OrganizationItem, error) {
	orgs, err := ListOrganizationsWithTimeout(cfg, timeout)
	if err != nil {
		return nil, err
	}
	activeSlug := cfg.ActiveOrgSlug()
	for i := range orgs {
		if strings.EqualFold(orgs[i].Slug, activeSlug) {
			return &orgs[i], nil
		}
	}
	if cfg.ActiveOrg == "" {
		for i := range orgs {
			if orgs[i].IsPlatform || orgs[i].Type == "platform" || orgs[i].Slug == "tld" {
				return &orgs[i], nil
			}
		}
	}
	return nil, fmt.Errorf("active workspace '%s' not found in your memberships — run 'tld workspace' to switch", activeSlug)
}
