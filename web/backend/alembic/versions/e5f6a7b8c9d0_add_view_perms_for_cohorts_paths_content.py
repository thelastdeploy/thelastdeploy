"""add cohorts.view, learning_paths.view, and content.view permissions

Revision ID: e5f6a7b8c9d0
Revises: d4e5f6a7b8c9
Create Date: 2026-12-01 11:35:00.000000

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


revision: str = "e5f6a7b8c9d0"
down_revision: Union[str, Sequence[str], None] = "d4e5f6a7b8c9"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None

NEW_PERMISSIONS = [
    ("cohorts.view", "View organization cohorts and enrolled rosters"),
    ("learning_paths.view", "View organization learning paths"),
    ("content.view", "View organization curriculum modules"),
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
            WHERE r.slug IN ('owner', 'admin', 'instructor')
              AND p.key IN ('cohorts.view', 'learning_paths.view', 'content.view')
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
                SELECT id FROM permissions WHERE key IN ('cohorts.view', 'learning_paths.view', 'content.view')
            )
            """
        )
    )
    conn.execute(
        sa.text("DELETE FROM permissions WHERE key IN ('cohorts.view', 'learning_paths.view', 'content.view')")
    )

