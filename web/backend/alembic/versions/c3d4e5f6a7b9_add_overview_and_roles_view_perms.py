"""add workspace.overview.view and roles.view permissions

Revision ID: c3d4e5f6a7b9
Revises: b2c3d4e5f6a8
Create Date: 2026-11-30 13:15:00.000000

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


revision: str = "c3d4e5f6a7b9"
down_revision: Union[str, Sequence[str], None] = "b2c3d4e5f6a8"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None

NEW_PERMISSIONS = [
    ("workspace.overview.view", "View Manage Workspace overview tab and summary metrics"),
    ("roles.view", "View organization roles and their assigned permissions"),
]


def upgrade() -> None:
    conn = op.get_bind()
    for key, desc in NEW_PERMISSIONS:
        conn.execute(
            sa.text(
                "INSERT INTO permissions (key, description) VALUES (:k, :d) ON CONFLICT (key) DO NOTHING"
            ),
            {"k": key, "d": desc},
        )

    conn.execute(
        sa.text(
            """
            INSERT INTO role_permissions (role_id, permission_id)
            SELECT r.id, p.id
            FROM roles r
            CROSS JOIN permissions p
            WHERE r.slug IN ('owner', 'admin')
              AND p.key IN ('workspace.overview.view', 'roles.view')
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
                SELECT id FROM permissions WHERE key IN ('workspace.overview.view', 'roles.view')
            )
            """
        )
    )
    conn.execute(
        sa.text("DELETE FROM permissions WHERE key IN ('workspace.overview.view', 'roles.view')")
    )

