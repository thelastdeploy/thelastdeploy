package curriculum

import (
	"fmt"
	"strings"

	"github.com/thelastdeploy/agent/internal/cache"
	"github.com/thelastdeploy/agent/internal/config"
	"github.com/thelastdeploy/agent/internal/ui"
)

// PrintList renders scoped curriculum listings: all tracks, modules in a track, or labs in a module.
func PrintList(cfg *config.Config, query string) error {
	baseDir := cfg.EffectiveChallengesDir()
	tracks, err := cache.LoadTracks(baseDir)
	if err != nil {
		return fmt.Errorf("load synced content: %w", err)
	}
	if len(tracks) == 0 {
		fmt.Println(ui.Warning.Render("No synced content found.") + " Run " + ui.Accent.Render("tld sync") + " first.")
		return nil
	}

	query = strings.TrimSpace(query)
	if query == "" {
		printTracksList(tracks)
		return nil
	}

	for _, t := range tracks {
		if strings.EqualFold(t.Name, query) {
			printModulesForTrack(t)
			return nil
		}
	}

	for _, t := range tracks {
		for _, m := range t.Modules {
			if strings.EqualFold(m.Module.ID, query) {
				return printLabsForModule(baseDir, m.Module)
			}
		}
	}

	return fmt.Errorf("track or module '%s' not found. Run 'tld list' to see available tracks", query)
}

func printTracksList(tracks []cache.TrackGroup) {
	fmt.Println()
	fmt.Println(ui.HeaderTitle.Render("Synced Tracks"))
	fmt.Println(ui.Divider(52))
	for _, t := range tracks {
		fmt.Printf("  %-24s %s\n",
			ui.SectionHdr.Render(t.Name),
			ui.Muted.Render(ui.Plural(len(t.Modules), "module", "modules")+" · "+ui.Plural(t.TotalLabs, "lab", "labs")),
		)
	}
	fmt.Println()
	fmt.Printf("%s %s\n\n", ui.Muted.Render("Next:"), ui.Accent.Render("tld list <track>")+" or "+ui.Accent.Render("tld"))
}

func printModulesForTrack(t cache.TrackGroup) {
	fmt.Println()
	fmt.Printf("%s %s\n", ui.HeaderTitle.Render("Track:"), ui.SectionHdr.Render(t.Name))
	fmt.Println(ui.Divider(64))
	for _, ms := range t.Modules {
		diff := ms.Module.Difficulty
		if diff == "" {
			diff = "core"
		}
		fmt.Printf("  %-34s %-12s %s\n",
			ui.Accent.Render(ui.Truncate(ms.Module.ID, 33)),
			ui.Muted.Render("["+diff+"]"),
			ui.Muted.Render(ui.Plural(ms.LabCount, "lab", "labs")),
		)
	}
	fmt.Println()
	fmt.Printf("%s %s\n\n", ui.Muted.Render("Next:"), ui.Accent.Render("tld list <module-id>"))
}

func printLabsForModule(baseDir string, mod *cache.Module) error {
	sections, err := cache.LoadModuleSections(baseDir, mod.ID)
	if err != nil {
		return fmt.Errorf("load module sections: %w", err)
	}

	fmt.Println()
	fmt.Printf("%s %s %s\n", ui.HeaderTitle.Render("Module:"), ui.SectionHdr.Render(mod.Title), ui.Muted.Render("("+mod.ID+")"))
	fmt.Println(ui.Divider(68))

	for _, sec := range sections {
		secTitle := sec.DirName
		if sec.Section != nil && sec.Section.Title != "" {
			secTitle = sec.Section.Title
		}
		fmt.Printf("  %s\n", ui.SectionHdr.Render(secTitle))
		for _, l := range sec.Labs {
			title := l.Title
			if title == "" {
				title = l.ID
			}
			fmt.Printf("    %-34s %s\n",
				ui.Accent.Render(ui.Truncate(l.ID, 33)),
				ui.Muted.Render(ui.Truncate(title, 40)),
			)
		}
	}
	fmt.Println()
	fmt.Printf("%s %s\n\n", ui.Muted.Render("Next:"), ui.Accent.Render("tld start <lab-id>"))
	return nil
}

