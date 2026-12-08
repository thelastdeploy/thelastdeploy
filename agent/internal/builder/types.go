package builder

// TLDBaseline records baseline content hashes from a pulled module so
// subsequent publishes can detect which modules, sections, or labs were modified.
type TLDBaseline struct {
	OriginalModuleID   string                         `json:"original_module_id"`
	BaselineModuleHash string                         `json:"baseline_module_hash"`
	Sections           map[string]BaselineSectionInfo `json:"sections"`
	Labs               map[string]BaselineLabInfo     `json:"labs"`
}

// BaselineSectionInfo stores baseline tracking metadata for a single section.
type BaselineSectionInfo struct {
	OriginalID   string `json:"original_id"`
	BaselineHash string `json:"baseline_hash"`
	Path         string `json:"path"`
}

// BaselineLabInfo stores baseline tracking metadata for a single lab.
type BaselineLabInfo struct {
	OriginalID   string `json:"original_id"`
	BaselineHash string `json:"baseline_hash"`
	SectionID    string `json:"section_id"`
	Path         string `json:"path"`
}

// BuilderLabInput is the payload for publishing a lab via /builder/modules.
type BuilderLabInput struct {
	ID                 string   `json:"id"`
	Title              string   `json:"title"`
	Order              int      `json:"order"`
	XP                 int      `json:"xp"`
	EstimatedMinutes   *int     `json:"estimated_minutes"`
	EnvironmentProfile string   `json:"environment_profile"`
	SeedCommands       []string `json:"seed_commands"`
	ValidatorScript    *string  `json:"validator_script"`
	CleanupScript      *string  `json:"cleanup_script"`
	ContentHash        string   `json:"content_hash"`
	IsOrgOwned         bool     `json:"is_org_owned"`
	OriginalID         string   `json:"original_id,omitempty"`
}

// BuilderSectionInput is the payload for publishing a section via /builder/modules.
type BuilderSectionInput struct {
	ID          string            `json:"id"`
	Title       string            `json:"title"`
	Order       int               `json:"order"`
	XP          int               `json:"xp"`
	Content     *string           `json:"content"`
	ContentHash string            `json:"content_hash"`
	IsOrgOwned  bool              `json:"is_org_owned"`
	OriginalID  string            `json:"original_id,omitempty"`
	Labs        []BuilderLabInput `json:"labs"`
}

// BuilderModuleInput is the payload for publishing a module via /builder/modules.
type BuilderModuleInput struct {
	ID               string                `json:"id"`
	Title            string                `json:"title"`
	Description      *string               `json:"description"`
	Topic            string                `json:"topic"`
	Difficulty       string                `json:"difficulty"`
	EstimatedMinutes *int                  `json:"estimated_minutes"`
	ContentHash      string                `json:"content_hash"`
	IsOrgOwned       bool                  `json:"is_org_owned"`
	OriginalID       string                `json:"original_id,omitempty"`
	Sections         []BuilderSectionInput `json:"sections"`
}

// LabExportItem represents an exported lab returned by /modules/<id>/export.
type LabExportItem struct {
	ID                 string   `json:"id"`
	Title              string   `json:"title"`
	Order              int      `json:"order"`
	EstimatedMinutes   *int     `json:"estimated_minutes"`
	EnvironmentProfile string   `json:"environment_profile"`
	SeedCommands       []string `json:"seed_commands"`
	ValidatorScript    *string  `json:"validator_script"`
	CleanupScript      *string  `json:"cleanup_script"`
	RawLabYAML         *string  `json:"raw_lab_yaml"`
	IsPythonValidator  bool     `json:"is_python_validator"`
	ContentHash        string   `json:"content_hash"`
}

// SectionExportItem represents an exported section returned by /modules/<id>/export.
type SectionExportItem struct {
	ID             string          `json:"id"`
	Title          string          `json:"title"`
	Order          int             `json:"order"`
	Content        *string         `json:"content"`
	RawSectionYAML *string         `json:"raw_section_yaml"`
	ContentHash    string          `json:"content_hash"`
	Labs           []LabExportItem `json:"labs"`
}

// ModuleExportResponse represents the /modules/<id>/export API response.
type ModuleExportResponse struct {
	ID               string              `json:"id"`
	Title            string              `json:"title"`
	Description      *string             `json:"description"`
	Topic            string              `json:"topic"`
	Difficulty       string              `json:"difficulty"`
	EstimatedMinutes *int                `json:"estimated_minutes"`
	RawModuleYAML    *string             `json:"raw_module_yaml"`
	ContentHash      string              `json:"content_hash"`
	Sections         []SectionExportItem `json:"sections"`
}

