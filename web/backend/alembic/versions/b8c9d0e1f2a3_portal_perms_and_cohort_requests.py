"""add portal.*.view permissions and cohort_enrollment_requests table

Revision ID: b8c9d0e1f2a3
Revises: a7b8c9d0e1f2
Create Date: 2026-12-04 13:05:00.000000

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


revision: str = "b8c9d0e1f2a3"
down_revision: Union[str, Sequence[str], None] = "a7b8c9d0e1f2"
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None

PORTAL_PERMISSIONS = [
    ("portal.modules.view", "Access the learner Modules page and org curriculum modules"),
    ("portal.paths.view", "Access the learner Learning Paths page"),
    ("portal.cohorts.view", "Access the learner Cohorts page and apply for enrollment"),
]


def upgrade() -> None:
    op.create_table(
        "cohort_enrollment_requests",
        sa.Column("id", sa.Integer(), autoincrement=True, nullable=False),
        sa.Column("organization_id", sa.Integer(), nullable=False),
        sa.Column("cohort_id", sa.Integer(), nullable=False),
        sa.Column("organization_membership_id", sa.Integer(), nullable=False),
        sa.Column("status", sa.String(length=20), server_default="pending", nullable=False),
        sa.Column("reviewed_by", sa.Integer(), nullable=True),
        sa.Column("reviewed_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.text("now()"), nullable=True),
        sa.ForeignKeyConstraint(
            ["cohort_id", "organization_id"],
            ["cohorts.id", "cohorts.organization_id"],
            ondelete="CASCADE",
        ),
        sa.ForeignKeyConstraint(
            ["organization_membership_id", "organization_id"],
            ["organization_memberships.id", "organization_memberships.organization_id"],
            ondelete="CASCADE",
        ),
        sa.ForeignKeyConstraint(["reviewed_by"], ["users.id"], ondelete="SET NULL"),
        sa.PrimaryKeyConstraint("id"),
        sa.UniqueConstraint("cohort_id", "organization_membership_id", name="uq_cohort_enrollment_req"),
    )

    conn = op.get_bind()
    for key, desc in PORTAL_PERMISSIONS:
        conn.execute(
            sa.text(
                "INSERT INTO permissions (key, description) VALUES (:k, :d) ON CONFLICT (key) DO NOTHING"
            ),
            {"k": key, "d": desc},
        )

    # Backfill portal.*.view for standard org roles (owner, admin, instructor, learner)
    conn.execute(
        sa.text(
            """
            INSERT INTO role_permissions (role_id, permission_id)
            SELECT DISTINCT r.id, p.id
            FROM roles r
            JOIN permissions p ON p.key IN ('portal.modules.view', 'portal.paths.view', 'portal.cohorts.view')
            WHERE r.slug IN ('owner', 'admin', 'instructor', 'learner')
            ON CONFLICT DO NOTHING
            """
        )
    )


def downgrade() -> None:
    op.drop_table("cohort_enrollment_requests")
    conn = op.get_bind()
    conn.execute(
        sa.text(
            """
            DELETE FROM role_permissions
            WHERE permission_id IN (
                SELECT id FROM permissions
                WHERE key IN ('portal.modules.view', 'portal.paths.view', 'portal.cohorts.view')
            )
            """
        )
    )
    conn.execute(
        sa.text(
            "DELETE FROM permissions WHERE key IN ('portal.modules.view', 'portal.paths.view', 'portal.cohorts.view')"
        )
    )

