"""widen modules.status and add cohorts.members.manage and content.status.manage permissions

Revision ID: a7b8c9d0e1f2
Revises: f6a7b8c9d0e1
Create Date: 2026-12-01 15:38:00.000000

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


revision: str = "a7b8c9d0e1f2"
down_revision: Union[str, Sequence[str], None] = "f6a7b8c9d0e1"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None

NEW_PERMISSIONS = [
    ("cohorts.members.manage", "Add or remove students in organization cohorts"),
    ("content.status.manage", "Activate or deactivate organization curriculum modules"),
]


def upgrade() -> None:
    op.alter_column(
        "modules",
        "status",
        existing_type=sa.String(length=20),
        type_=sa.String(length=32),
        existing_nullable=False,
    )

    conn = op.get_bind()
    for key, desc in NEW_PERMISSIONS:
        conn.execute(
            sa.text(
                "INSERT INTO permissions (key, description) VALUES (:k, :d) ON CONFLICT (key) DO NOTHING"
            ),
            {"k": key, "d": desc},
        )

    # Backfill cohorts.members.manage for roles that had cohorts.manage (and owner/admin/instructor)
    conn.execute(
        sa.text(
            """
            INSERT INTO role_permissions (role_id, permission_id)
            SELECT DISTINCT r.id, p.id
            FROM roles r
            JOIN permissions p ON p.key = 'cohorts.members.manage'
            LEFT JOIN role_permissions rp ON rp.role_id = r.id
            LEFT JOIN permissions p2 ON p2.id = rp.permission_id AND p2.key = 'cohorts.manage'
            WHERE r.slug IN ('owner', 'admin', 'instructor') OR p2.id IS NOT NULL
            ON CONFLICT DO NOTHING
            """
        )
    )

    # Backfill content.status.manage for roles that had content.publish/verify (and owner/admin/instructor)
    conn.execute(
        sa.text(
            """
            INSERT INTO role_permissions (role_id, permission_id)
            SELECT DISTINCT r.id, p.id
            FROM roles r
            JOIN permissions p ON p.key = 'content.status.manage'
            LEFT JOIN role_permissions rp ON rp.role_id = r.id
            LEFT JOIN permissions p2 ON p2.id = rp.permission_id AND p2.key IN ('content.publish', 'content.verify')
            WHERE r.slug IN ('owner', 'admin', 'instructor') OR p2.id IS NOT NULL
            ON CONFLICT DO NOTHING
            """
        )
    )


def downgrade() -> None:
    conn = op.get_bind()
    conn.execute(
        sa.text(
            """
            DELETE FROM role_permissions
            WHERE permission_id IN (
                SELECT id FROM permissions WHERE key IN ('cohorts.members.manage', 'content.status.manage')
            )
            """
        )
    )
    conn.execute(
        sa.text("DELETE FROM permissions WHERE key IN ('cohorts.members.manage', 'content.status.manage')")
    )
    op.alter_column(
        "modules",
        "status",
        existing_type=sa.String(length=32),
        type_=sa.String(length=20),
        existing_nullable=False,
    )
