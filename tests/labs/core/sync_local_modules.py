#!/usr/bin/env python3
"""Overlay local modules/ YAML & scripts into the tld-dev challenges cache."""
import json
import os
import shutil
import sys
from pathlib import Path

import yaml


def sync_modules(modules_dir: Path, challenges_dir: Path) -> int:
    if not modules_dir.is_dir():
        return 0
    challenges_dir.mkdir(parents=True, exist_ok=True)
    updated_labs = 0

    for mod_path in sorted(modules_dir.iterdir()):
        mod_yaml = mod_path / "module.yaml"
        if not mod_path.is_dir() or not mod_yaml.is_file():
            continue

        mod_data = yaml.safe_load(mod_yaml.read_text(encoding="utf-8")) or {}
        mod_id = mod_data.get("id") or mod_path.name
        dst_mod = challenges_dir / mod_id
        dst_mod.mkdir(parents=True, exist_ok=True)

        sections = mod_data.get("sections") or []
        est_mins = mod_data.get("estimated_minutes")
        if est_mins is None and mod_data.get("estimated_hours") is not None:
            est_mins = int(mod_data["estimated_hours"]) * 60

        mod_json = {
            "id": mod_id,
            "title": mod_data.get("title", mod_id),
            "description": mod_data.get("description", ""),
            "topic": mod_data.get("topic", ""),
            "difficulty": mod_data.get("difficulty", ""),
            "estimated_minutes": est_mins or 0,
            "total_xp": mod_data.get("xp_reward", 0),
            "total_sections": len(sections),
            "shared_seed": mod_data.get("shared_seed") or [],
            "version": mod_data.get("version", 1),
            "is_official_verified": bool(mod_data.get("verified", False)),
        }
        (dst_mod / "module.json").write_text(
            json.dumps(mod_json), encoding="utf-8"
        )

        sec_root = mod_path / "sections"
        if not sec_root.is_dir():
            continue

        for sec_path in sorted(sec_root.iterdir()):
            labs_root = sec_path / "labs"
            if not sec_path.is_dir() or not labs_root.is_dir():
                continue

            for lab_path in sorted(labs_root.iterdir()):
                lab_yaml = lab_path / "lab.yaml"
                if not lab_path.is_dir() or not lab_yaml.is_file():
                    continue

                lab_data = yaml.safe_load(lab_yaml.read_text(encoding="utf-8")) or {}
                lab_id = lab_data.get("id") or lab_path.name
                dst_lab = dst_mod / "sections" / sec_path.name / "labs" / lab_path.name
                dst_lab.mkdir(parents=True, exist_ok=True)

                setup = lab_data.get("setup") or {}
                lab_json = {
                    "id": lab_id,
                    "title": lab_data.get("title", lab_id),
                    "seed_commands": setup.get("seed_commands") or [],
                    "environment": lab_data.get("environment") or {},
                    "xp": lab_data.get("xp", 0),
                    "estimated_minutes": lab_data.get("estimated_minutes", 0),
                    "version": lab_data.get("version", 1),
                }
                (dst_lab / "lab.json").write_text(
                    json.dumps(lab_json), encoding="utf-8"
                )

                for fname in ("validator.sh", "cleanup.sh", "lab.yaml"):
                    src_file = lab_path / fname
                    if src_file.is_file():
                        shutil.copy2(src_file, dst_lab / fname)
                for exe in ("validator.sh", "cleanup.sh"):
                    dst_exe = dst_lab / exe
                    if dst_exe.is_file():
                        os.chmod(dst_exe, 0o755)

                updated_labs += 1

    return updated_labs


if __name__ == "__main__":
    if len(sys.argv) != 3:
        print(f"Usage: {sys.argv[0]} <modules_dir> <challenges_dir>", file=sys.stderr)
        sys.exit(1)
    count = sync_modules(Path(sys.argv[1]), Path(sys.argv[2]))
    print(f"Synced {count} local labs.")

