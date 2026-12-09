package api

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"github.com/thelastdeploy/agent/internal/config"
)

func TestHasPermission(t *testing.T) {
	org := &OrganizationItem{
		Slug:        "apex-univ",
		Permissions: []string{"content.publish", "portal.modules.view"},
	}
	if !HasPermission(org, "content.publish") {
		t.Fatal("expected content.publish to be granted")
	}
	if HasPermission(org, "platform.admin") {
		t.Fatal("expected platform.admin to be denied")
	}
	if HasPermission(nil, "content.publish") {
		t.Fatal("expected nil org to deny permissions")
	}
}

func TestResolveActiveWorkspaceRejectsMissingOrg(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_ = json.NewEncoder(w).Encode([]OrganizationItem{
			{ID: 1, Name: "Personal", Slug: "tld", Type: "platform", IsPlatform: true},
			{ID: 2, Name: "Apex", Slug: "apex-univ", Type: "org", Permissions: []string{"content.publish"}},
		})
	}))
	defer srv.Close()

	cfg := &config.Config{
		APIBaseURL: srv.URL,
		AuthToken:  "test-token",
		ActiveOrg:  "deleted-org",
	}
	if _, err := ResolveActiveWorkspaceWithTimeout(cfg, 2*time.Second); err == nil {
		t.Fatal("expected error when active_org is missing from memberships, got nil")
	}

	cfg.ActiveOrg = "apex-univ"
	ws, err := ResolveActiveWorkspaceWithTimeout(cfg, 2*time.Second)
	if err != nil {
		t.Fatalf("unexpected error resolving apex-univ: %v", err)
	}
	if ws.Slug != "apex-univ" {
		t.Fatalf("expected apex-univ, got %s", ws.Slug)
	}

	cfg.ActiveOrg = ""
	ws, err = ResolveActiveWorkspaceWithTimeout(cfg, 2*time.Second)
	if err != nil {
		t.Fatalf("unexpected error resolving default platform org: %v", err)
	}
	if ws.Slug != "tld" {
		t.Fatalf("expected tld fallback when ActiveOrg is empty, got %s", ws.Slug)
	}
}
