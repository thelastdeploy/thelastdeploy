"""split members.manage into members.delete and add invitations.view, access_requests.view, access_requests.manage

Revision ID: f6a7b8c9d0e1
Revises: e5f6a7b8c9d0
Create Date: 2026-12-01 11:47:00.000000

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


revision: str = "f6a7b8c9d0e1"
down_revision: Union[str, Sequence[str], None] = "e5f6a7b8c9d0"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None

NEW_PERMISSIONS = [
    ("invitations.view", "View organization invitations and invitation statistics"),
    ("access_requests.view", "View organization domain access requests"),
    ("access_requests.manage", "Approve or reject organization domain access requests"),
]


def upgrade() -> None:
    conn = op.get_bind()

    # Rename members.manage -> members.delete if present, else ensure members.delete exists
    conn.execute(
        sa.text(
            """
            UPDATE permissions
            SET key = 'members.delete',
                description = 'Remove members from the organization'
            WHERE key = 'members.manage'
              AND NOT EXISTS (SELECT 1 FROM permissions WHERE key = 'members.delete')
            """
        )
    )
    conn.execute(
        sa.text(
            """
            INSERT INTO permissions (key, description)
            VALUES ('members.delete', 'Remove members from the organization')
            ON CONFLICT (key) DO NOTHING
            """
        )
    )

    for key, desc in NEW_PERMISSIONS:
        conn.execute(
            sa.text(
                "INSERT INTO permissions (key, description) VALUES (:k, :d) ON CONFLICT (key) DO NOTHING"
            ),
            {"k": key, "d": desc},
        )

    # Backfill roles that had invitations.manage with the split view/access-request permissions
    conn.execute(
        sa.text(
            """
            INSERT INTO role_permissions (role_id, permission_id)
            SELECT DISTINCT rp.role_id, p_new.id
            FROM role_permissions rp
            JOIN permissions p_old ON p_old.id = rp.permission_id AND p_old.key = 'invitations.manage'
            CROSS JOIN permissions p_new
            WHERE p_new.key IN ('invitations.view', 'access_requests.view', 'access_requests.manage')
            ON CONFLICT DO NOTHING
            """
        )
    )

    # Ensure owner & admin roles have all of them
    conn.execute(
        sa.text(
            """
            INSERT INTO role_permissions (role_id, permission_id)
            SELECT r.id, p.id
            FROM roles r
            CROSS JOIN permissions p
            WHERE r.slug IN ('owner', 'admin')
              AND p.key IN ('members.delete', 'invitations.view', 'access_requests.view', 'access_requests.manage')
            ON CONFLICT DO NOTHING
            """
        )
    )


def downgrade() -> None:
    conn = op.get_bind()
    conn.execute(
        sa.text(
            """
            UPDATE permissions
            SET key = 'members.manage',
                description = 'Manage organization members'
            WHERE key = 'members.delete'
              AND NOT EXISTS (SELECT 1 FROM permissions WHERE key = 'members.manage')
            """
        )
    )
    conn.execute(
        sa.text(
            """
            DELETE FROM role_permissions
            WHERE permission_id IN (
                SELECT id FROM permissions WHERE key IN ('invitations.view', 'access_requests.view', 'access_requests.manage')
            )
            """
        )
    )
    conn.execute(
        sa.text("DELETE FROM permissions WHERE key IN ('invitations.view', 'access_requests.view', 'access_requests.manage')")
    )

