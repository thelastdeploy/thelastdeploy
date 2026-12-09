// agent/cmd/workspace.go
package cmd

import (
	"fmt"
	"strings"

	"github.com/thelastdeploy/agent/internal/api"
	"github.com/thelastdeploy/agent/internal/config"
)

func runWorkspace(args []string) error {
	cfg, err := config.Load()
	if err != nil {
		return fmt.Errorf("load config: %w", err)
	}

	if cfg.AuthToken == "" {
		return fmt.Errorf("you are not logged in. Run 'tld login' first")
	}

	orgs, err := api.ListOrganizations(cfg)
	if err != nil {
		return err
	}

	if len(args) == 0 {
		printWorkspaceList(orgs, cfg.ActiveOrgSlug())
		return nil
	}

	if args[0] == "switch" {
		if len(args) < 2 {
			return fmt.Errorf("usage: tld workspace switch <organization-slug>")
		}
		targetSlug := strings.TrimSpace(args[1])

		var found *api.OrganizationItem
		for i := range orgs {
			if strings.EqualFold(orgs[i].Slug, targetSlug) {
				found = &orgs[i]
				break
			}
		}

		if found == nil {
			return fmt.Errorf("you are not a member of '%s'. Run 'tld workspace' to see available workspaces", targetSlug)
		}

		cfg.ActiveOrg = found.Slug
		if found.IsPlatform || found.Type == "platform" {
			cfg.ActiveOrgType = "platform"
		} else {
			cfg.ActiveOrgType = found.Type
		}
		if err := config.Save(cfg); err != nil {
			return fmt.Errorf("failed to save workspace configuration: %w", err)
		}

		rolesStr := "Member"
		if len(found.Roles) > 0 {
			rolesStr = strings.Join(found.Roles, ", ")
		}

		displayName := found.Name
		if found.Slug == "tld" {
			displayName = "Personal (The Last Deploy)"
		}

		fmt.Printf("\n\x1b[32m✓ Switched active workspace to:\x1b[0m \x1b[1m%s\x1b[0m (%s)\n", displayName, found.Slug)
		fmt.Printf("  Role: %s • XP: %d\n", rolesStr, found.TotalXP)
		fmt.Println("  Subsequent operations (check, status, sync) will execute in this workspace context.")
		return nil
	}

	return fmt.Errorf("unknown workspace subcommand '%s'. Usage: tld workspace [switch <slug>]", args[0])
}

func printWorkspaceList(orgs []api.OrganizationItem, currentActive string) {
	fmt.Println("\x1b[1;36mAvailable Workspaces:\x1b[0m")
	for _, org := range orgs {
		isActive := strings.ToLower(org.Slug) == strings.ToLower(currentActive)
		marker := "  "
		badge := ""
		if isActive {
			marker = "\x1b[32m► \x1b[0m"
			badge = " \x1b[1;32m[active]\x1b[0m"
		}

		displayName := org.Name
		if org.Slug == "tld" {
			displayName = "Personal (The Last Deploy)"
		}

		rolesStr := "Member"
		if len(org.Roles) > 0 {
			rolesStr = strings.Join(org.Roles, ", ")
		}

		fmt.Printf("%s\x1b[1m%-28s\x1b[0m \x1b[33m(%s)\x1b[0m%s\n", marker, displayName, org.Slug, badge)
		fmt.Printf("    Role: %-15s XP: %d\n", rolesStr, org.TotalXP)
	}
	fmt.Println()
	fmt.Println("To switch active workspace, run:")
	fmt.Println("  \x1b[36mtld workspace switch <slug>\x1b[0m")
}
