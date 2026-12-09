# web/backend/app/routers/builder.py

import json
import logging
import httpx
import yaml
import hashlib
from datetime import datetime, timezone
from fastapi import APIRouter, Depends, HTTPException, status, BackgroundTasks
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, delete
from app.dependencies import get_db, get_current_user, get_current_organization, require_permission
from app.hashing import compute_module_hash, compute_section_hash, compute_lab_hash
from app.models import (
    User, Module, Section, Lab, LabProgress, SectionProgress,
    Organization, OrganizationMembership
)
from app.services import log_audit_event
from app.services.curriculum.helpers import is_module_verified
from app.settings.service import SettingsService
from app.schemas import (
    BuilderModuleInput,
    BuilderModuleResponse,
    BuilderDraftListItem,
)
from app.config import settings

router = APIRouter()
logger = logging.getLogger(__name__)


def _calculate_validator_hash(script: str | None) -> str | None:
    if not script:
        return None
    normalized = script.encode('utf-8').replace(b"\r\n", b"\n").rstrip()
    return hashlib.sha256(normalized).hexdigest()


async def push_to_github_task(module_id: str, files: dict, commit_message: str):
    """Background task to commit multiple files atomically using Git Data API."""
    if not settings.GITHUB_TOKEN:
        logger.warning("[GitHub Integration] GITHUB_TOKEN not configured. Skipping GitHub push.")
        return

    headers = {
        "Authorization": f"token {settings.GITHUB_TOKEN}",
        "Accept": "application/vnd.github.v3+json",
        "User-Agent": "DevLab-Backend"
    }
    repo = settings.CHALLENGES_REPO
    branch = settings.CHALLENGES_BRANCH

    async with httpx.AsyncClient(timeout=30.0) as client:
        try:
            # 1. Get reference for the target branch
            ref_url = f"https://api.github.com/repos/{repo}/git/ref/heads/{branch}"
            ref_resp = await client.get(ref_url, headers=headers)
            if ref_resp.status_code != 200:
                logger.error("[GitHub Integration] Failed to get branch reference: %s", ref_resp.text)
                return
            
            ref_data = ref_resp.json()
            base_commit_sha = ref_data["object"]["sha"]

            # 2. Get the base commit tree SHA
            commit_url = f"https://api.github.com/repos/{repo}/git/commits/{base_commit_sha}"
            commit_resp = await client.get(commit_url, headers=headers)
            if commit_resp.status_code != 200:
                logger.error("[GitHub Integration] Failed to get base commit details: %s", commit_resp.text)
                return
            
            commit_data = commit_resp.json()
            base_tree_sha = commit_data["tree"]["sha"]

            # 3. Create a new Tree containing the updated files
            tree_entries = []
            for filepath, content in files.items():
                tree_entries.append({
                    "path": filepath,
                    "mode": "100644",
                    "type": "blob",
                    "content": content
                })

            tree_url = f"https://api.github.com/repos/{repo}/git/trees"
            tree_payload = {
                "base_tree": base_tree_sha,
                "tree": tree_entries
            }
            tree_resp = await client.post(tree_url, headers=headers, json=tree_payload)
            if tree_resp.status_code not in (200, 201):
                logger.error("[GitHub Integration] Failed to create git tree: %s", tree_resp.text)
                return
            
            new_tree_sha = tree_resp.json()["sha"]

            # 4. Create the Commit object
            commits_url = f"https://api.github.com/repos/{repo}/git/commits"
            commit_payload = {
                "message": commit_message,
                "tree": new_tree_sha,
                "parents": [base_commit_sha]
            }
            new_commit_resp = await client.post(commits_url, headers=headers, json=commit_payload)
            if new_commit_resp.status_code not in (200, 201):
                logger.error("[GitHub Integration] Failed to create commit: %s", new_commit_resp.text)
                return
            
            new_commit_sha = new_commit_resp.json()["sha"]

            # 5. Update the Reference for the branch
            update_ref_url = f"https://api.github.com/repos/{repo}/git/refs/heads/{branch}"
            update_ref_payload = {
                "sha": new_commit_sha,
                "force": False
            }
            patch_resp = await client.patch(update_ref_url, headers=headers, json=update_ref_payload)
            if patch_resp.status_code != 200:
                logger.error("[GitHub Integration] Failed to update reference: %s", patch_resp.text)
                return

            logger.info("[GitHub Integration] Successfully committed %d files to branch %s in 1 single atomic commit! (Commit SHA: %s)", len(files), branch, new_commit_sha)

        except Exception as e:
            logger.error("[GitHub Integration] Error performing atomic GitHub commit: %s", e)


def build_github_challenge_files(
    module_id: str,
    title: str,
    description: str | None,
    topic: str,
    difficulty: str,
    estimated_minutes: int | None,
    tags: list[str] = [],
    sections: list[dict] = [],
    is_verified: bool = False,
    version: int = 1,
) -> dict[str, str]:
    github_files = {}
    base_path = f"challenges/{module_id}"

    module_yaml_data = {
        "id": module_id,
        "title": title,
        "description": description,
        "topic": topic,
        "difficulty": difficulty,
        "estimated_minutes": estimated_minutes,
        "version": version,
    }
    if is_verified:
        module_yaml_data["verified"] = True

    github_files[f"{base_path}/module.yaml"] = yaml.safe_dump(module_yaml_data, sort_keys=False)

    for sec in sections:
        sec_folder = f"{sec['order']:02d}-{sec['id']}"
        sec_base = f"{base_path}/sections/{sec_folder}"

        sec_yaml_data = {
            "id": sec["id"],
            "title": sec["title"],
            "order": sec["order"],
            "xp": sec["xp"],
        }
        github_files[f"{sec_base}/section.yaml"] = yaml.safe_dump(sec_yaml_data, sort_keys=False)

        if sec.get("content"):
            github_files[f"{sec_base}/content.md"] = sec["content"]

        for lab in sec.get("labs", []):
            lab_base = f"{sec_base}/labs/{lab['id']}"

            seed_cmds = lab.get("seed_commands")
            if isinstance(seed_cmds, str):
                try:
                    seed_cmds = json.loads(seed_cmds)
                except Exception:
                    pass

            lab_yaml_data = {
                "id": lab["id"],
                "title": lab["title"],
                "order": lab.get("order", 1),
                "xp": lab["xp"],
                "estimated_minutes": lab.get("estimated_minutes"),
                "environment": {
                    "profile": lab.get("environment_profile") or "tld-ubuntu",
                },
                "version": lab.get("version", 1),
            }
            if seed_cmds:
                lab_yaml_data["setup"] = {
                    "seed_commands": seed_cmds,
                }
            github_files[f"{lab_base}/lab.yaml"] = yaml.safe_dump(lab_yaml_data, sort_keys=False)

            val_script = lab.get("validator_script")
            if val_script:
                val_ext = "sh"
                if "import " in val_script or "def " in val_script:
                    val_ext = "py"
                github_files[f"{lab_base}/validator.{val_ext}"] = val_script

    return github_files


# ---------------------------------------------------------------------------
# POST /builder/modules (Publish/Submit a Module from the CLI)
# ---------------------------------------------------------------------------
@router.post("/builder/modules", response_model=BuilderModuleResponse, status_code=status.HTTP_201_CREATED)
async def publish_module_from_cli(
    body: BuilderModuleInput,
    background_tasks: BackgroundTasks,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
    org_and_mem: tuple[Organization, OrganizationMembership] = Depends(get_current_organization),
    _perm: OrganizationMembership = Depends(require_permission("content.publish")),
):
    organization, membership = org_and_mem
    is_platform_org = organization.type == "platform"
    if not is_platform_org:
        allow_custom = await SettingsService.get_effective_setting(db, organization.id, "content.allow_custom_modules")
        if allow_custom is False:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Custom module authoring is disabled for this organization.",
            )
    platform_org_id = await db.scalar(select(Organization.id).where(Organization.type == "platform"))

    # 1. Resolve module ID in current organization (composite PK: id + owner_organization_id, no forced slug prefix)
    module_id = body.id

    stmt = select(Module).where(
        Module.owner_organization_id == organization.id,
        Module.id == module_id,
    )
    result = await db.execute(stmt)
    existing_module = result.scalar_one_or_none()

    if existing_module:
        # If it exists, only the author or org admin can overwrite it, and only if it's not verified yet
        if existing_module.author_id is not None and existing_module.author_id != current_user.id:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Module ID is already taken by another author in this organization",
            )
        if is_module_verified(existing_module.status):
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Cannot modify or overwrite an officially verified module.",
            )

    # 2. Process Sections and Labs with Selective Persistence
    resolved_section_ids: list[str] = []

    for s_input in body.sections:
        if s_input.is_org_owned:
            # Section is org-owned: use provided ID directly (composite PK: id + owner_organization_id)
            sec_id = s_input.id

            resolved_lab_ids: list[str] = []
            for l_input in s_input.labs:
                if l_input.is_org_owned:
                    # Lab is org-owned: persist new/updated Lab record
                    lab_id = l_input.id

                    seed_cmds_json = json.dumps(l_input.seed_commands) if l_input.seed_commands else None
                    val_hash = _calculate_validator_hash(l_input.validator_script)

                    lab_xp = l_input.xp if (l_input.xp and l_input.xp > 0) else 30
                    l_res = await db.execute(select(Lab).where(Lab.id == lab_id, Lab.owner_organization_id == organization.id))
                    lab = l_res.scalar_one_or_none()
                    if not lab:
                        lab = Lab(
                            id=lab_id,
                            owner_organization_id=organization.id,
                            title=l_input.title,
                            xp=lab_xp,
                            estimated_minutes=l_input.estimated_minutes,
                            environment_profile=l_input.environment_profile or "tld-ubuntu",
                            content_hash=l_input.content_hash,
                            seed_commands=seed_cmds_json,
                            version=1,
                            validator_hash=val_hash,
                            validator_script=l_input.validator_script,
                            created_by=current_user.id,
                        )
                        db.add(lab)
                    else:
                        lab.title = l_input.title
                        lab.xp = lab_xp
                        lab.estimated_minutes = l_input.estimated_minutes
                        lab.environment_profile = l_input.environment_profile or lab.environment_profile
                        lab.content_hash = l_input.content_hash
                        lab.seed_commands = seed_cmds_json
                        lab.validator_hash = val_hash
                        lab.validator_script = l_input.validator_script
                        db.add(lab)
                    await db.flush()
                    resolved_lab_ids.append(lab_id)
                else:
                    # Unchanged platform lab reference
                    tld_lab_id = l_input.original_id or l_input.id
                    tld_lab = (await db.execute(select(Lab).where(Lab.id == tld_lab_id, Lab.owner_organization_id == platform_org_id))).scalar_one_or_none()
                    if not tld_lab:
                        raise HTTPException(
                            status_code=status.HTTP_400_BAD_REQUEST,
                            detail=f"Referenced platform lab '{tld_lab_id}' does not exist.",
                        )
                    resolved_lab_ids.append(tld_lab_id)

            # Upsert Section record
            sec_xp = s_input.xp if (s_input.xp and s_input.xp > 0) else 10
            s_res = await db.execute(select(Section).where(Section.id == sec_id, Section.owner_organization_id == organization.id))
            section = s_res.scalar_one_or_none()
            if not section:
                section = Section(
                    id=sec_id,
                    owner_organization_id=organization.id,
                    title=s_input.title,
                    xp=sec_xp,
                    content=s_input.content,
                    content_hash=s_input.content_hash,
                    labs=resolved_lab_ids,
                    version=1,
                    created_by=current_user.id,
                )
                db.add(section)
            else:
                section.title = s_input.title
                section.xp = sec_xp
                section.content = s_input.content
                section.content_hash = s_input.content_hash
                section.labs = resolved_lab_ids
                db.add(section)
            await db.flush()
            resolved_section_ids.append(sec_id)
        else:
            # Unchanged platform section reference
            tld_sec_id = s_input.original_id or s_input.id
            tld_sec = (await db.execute(select(Section).where(Section.id == tld_sec_id, Section.owner_organization_id == platform_org_id))).scalar_one_or_none()
            if not tld_sec:
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail=f"Referenced platform section '{tld_sec_id}' does not exist.",
                )
            resolved_section_ids.append(tld_sec_id)

    # 3. Setup/overwrite Module row
    module_data = {
        "id": module_id,
        "owner_organization_id": organization.id,
        "title": body.title,
        "description": body.description,
        "topic": body.topic,
        "difficulty": body.difficulty,
        "estimated_minutes": body.estimated_minutes,
        "version": 1,
        "total_xp": 0,  # Unverified modules have 0 XP
        "sections": resolved_section_ids,
        "content_hash": body.content_hash,
        "author_id": current_user.id,
        "updated_by": current_user.id,
        "status": "published",
        "submitted_at": datetime.now(timezone.utc),
    }

    if existing_module:
        for key, val in module_data.items():
            setattr(existing_module, key, val)
        module = existing_module
    else:
        module = Module(**module_data)
        db.add(module)

    await db.commit()
    await db.refresh(module)

    await log_audit_event(
        db,
        action="module.submitted",
        entity_type="module",
        entity_id=module.id,
        actor_user_id=current_user.id,
        organization_id=organization.id,
        metadata={"id": module.id, "sections_count": len(resolved_section_ids)},
    )

    # 4. Generate the YAML payload and trigger GitHub push in the background
    sections_data = [
        {
            "id": s.id,
            "title": s.title,
            "order": s.order,
            "xp": 0,
            "content": s.content,
            "labs": [
                {
                    "id": l.id,
                    "title": l.title,
                    "xp": 0,
                    "estimated_minutes": l.estimated_minutes,
                    "seed_commands": l.seed_commands,
                    "validator_script": l.validator_script,
                    "version": 1,
                }
                for l in s.labs
            ],
        }
        for s in body.sections
    ]
    github_files = build_github_challenge_files(
        module_id=body.id,
        title=body.title,
        description=body.description,
        topic=body.topic,
        difficulty=body.difficulty,
        estimated_minutes=body.estimated_minutes,
        tags=[],
        sections=sections_data,
        is_verified=False,
        version=1,
    )

    # Enqueue GitHub commit as a background task
    background_tasks.add_task(
        push_to_github_task,
        body.id,
        github_files,
        f"Add community challenge: {body.title}"
    )

    return BuilderModuleResponse(
        id=module.id,
        title=module.title,
        status=module.status,
        is_official_verified=is_module_verified(module.status),
        total_sections=module.total_sections,
        total_xp=module.total_xp,
        created_at=module.created_at,
    )


# ---------------------------------------------------------------------------
# GET /builder/modules (List my authored modules)
# ---------------------------------------------------------------------------
@router.get("/builder/modules", response_model=list[BuilderDraftListItem])
async def list_my_modules(
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    stmt = select(Module).where(Module.author_id == current_user.id).order_by(Module.created_at.desc())
    result = await db.execute(stmt)
    modules = result.scalars().all()

    return [
        BuilderDraftListItem(
            id=m.id,
            title=m.title,
            topic=m.topic,
            difficulty=m.difficulty,
            total_sections=m.total_sections,
            total_xp=m.total_xp,
            status=m.status,
            is_official_verified=is_module_verified(m.status),
            created_at=m.created_at,
            submitted_at=m.submitted_at,
        )
        for m in modules
    ]


# ---------------------------------------------------------------------------
# DELETE /builder/modules/{module_id} (Delete Module)
# ---------------------------------------------------------------------------
@router.delete("/builder/modules/{module_id}")
async def delete_module(
    module_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
    org: Organization = Depends(get_current_organization),
    _: OrganizationMembership = Depends(require_permission("content.publish")),
):
    stmt = select(Module).where(
        Module.id == module_id,
        Module.owner_organization_id == org.id,
    )
    result = await db.execute(stmt)
    module = result.scalar_one_or_none()

    if not module:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Module not found")

    # Only unverified modules can be deleted
    if is_module_verified(module.status):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Cannot delete a verified module."
        )

    org_mem_ids = select(OrganizationMembership.id).where(OrganizationMembership.organization_id == org.id)

    # CASCADE delete Sections & Labs scoped to this organization
    sec_ids = module.sections or []
    if sec_ids:
        sec_rows = (
            await db.execute(
                select(Section).where(
                    Section.id.in_(sec_ids),
                    Section.owner_organization_id == org.id,
                )
            )
        ).scalars().all()
        lab_ids = [lid for s in sec_rows for lid in (s.labs or [])]
        if lab_ids:
            await db.execute(
                delete(LabProgress).where(
                    LabProgress.lab_id.in_(lab_ids),
                    LabProgress.organization_membership_id.in_(org_mem_ids),
                )
            )
            await db.execute(
                delete(Lab).where(
                    Lab.id.in_(lab_ids),
                    Lab.owner_organization_id == org.id,
                )
            )
        await db.execute(
            delete(SectionProgress).where(
                SectionProgress.section_id.in_(sec_ids),
                SectionProgress.organization_membership_id.in_(org_mem_ids),
            )
        )
        await db.execute(
            delete(Section).where(
                Section.id.in_(sec_ids),
                Section.owner_organization_id == org.id,
            )
        )

    await db.execute(
        delete(Module).where(
            Module.id == module_id,
            Module.owner_organization_id == org.id,
        )
    )

    await db.commit()
    return {"detail": f"Module '{module_id}' deleted successfully."}


# ---------------------------------------------------------------------------
# POST /builder/modules/{module_id}/submit (Submit Module for Verification)
# ---------------------------------------------------------------------------
@router.post("/builder/modules/{module_id}/submit", response_model=dict)
async def submit_module_for_verification(
    module_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user),
    org: Organization = Depends(get_current_organization),
    _: OrganizationMembership = Depends(require_permission("content.publish")),
):
    stmt = select(Module).where(
        Module.id == module_id,
        Module.owner_organization_id == org.id,
    )
    result = await db.execute(stmt)
    module = result.scalar_one_or_none()

    if not module:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Module not found")

    if is_module_verified(module.status):
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Module is already verified.")

    if not module.sections or len(module.sections) == 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Module must contain at least one section before submitting for verification."
        )

    module.status = "pending"
    module.submitted_at = datetime.now(timezone.utc)
    db.add(module)
    await db.commit()

    await log_audit_event(
        db,
        action="module.submitted_for_verification",
        entity_type="module",
        entity_id=module.id,
        actor_user_id=current_user.id,
        organization_id=module.owner_organization_id,
        metadata={"id": module.id, "title": module.title},
    )

    return {"detail": f"Module '{module.title}' has been submitted for platform maintainer verification."}
