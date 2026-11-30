"""granular category settings permissions and remove organization.manage and settings.manage

Revision ID: d4e5f6a7b8c9
Revises: c3d4e5f6a7b9
Create Date: 2026-11-30 13:32:00.000000

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


revision: str = "d4e5f6a7b8c9"
down_revision: Union[str, Sequence[str], None] = "c3d4e5f6a7b9"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None

NEW_PERMISSIONS = [
    ("settings.analytics.manage", "Modify analytics-related organization settings"),
    ("settings.learning_paths.manage", "Modify learning-path-related organization settings"),
]

REMOVED_PERMISSIONS = ("organization.manage", "settings.manage")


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
              AND p.key IN ('settings.analytics.manage', 'settings.learning_paths.manage')
            ON CONFLICT DO NOTHING
            """
        )
    )

    conn.execute(
        sa.text(
            """
            DELETE FROM role_permissions
            WHERE permission_id IN (
                SELECT id FROM permissions WHERE key IN ('organization.manage', 'settings.manage')
            )
            """
        )
    )
    conn.execute(
        sa.text(
            "DELETE FROM permissions WHERE key IN ('organization.manage', 'settings.manage')"
        )
    )


def downgrade() -> None:
    conn = op.get_bind()
    for key, desc in [
        ("organization.manage", "Manage organization settings, domains, and profile"),
        ("settings.manage", "Modify values of any enabled organization setting"),
    ]:
        conn.execute(
            sa.text(
                "INSERT INTO permissions (key, description) VALUES (:k, :d) ON CONFLICT (key) DO NOTHING"
            ),
            {"k": key, "d": desc},
        )
    conn.execute(
        sa.text(
            """
            DELETE FROM role_permissions
            WHERE permission_id IN (
                SELECT id FROM permissions WHERE key IN ('settings.analytics.manage', 'settings.learning_paths.manage')
            )
            """
        )
    )
    conn.execute(
        sa.text(
            "DELETE FROM permissions WHERE key IN ('settings.analytics.manage', 'settings.learning_paths.manage')"
        )
    )

