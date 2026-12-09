# web/backend/app/models/org.py

from datetime import datetime
from typing import TYPE_CHECKING
from sqlalchemy import BigInteger, DateTime, ForeignKey, Index, Integer, String, UniqueConstraint, func, text
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column, relationship
from app.database import Base

if TYPE_CHECKING:
    from app.models.cohort import Cohort, CohortMembership, LearningPath
    from app.models.curriculum import LabProgress, SectionProgress
    from app.models.rbac import Role
    from app.models.user import User


class Organization(Base):
    __tablename__ = "organizations"
    __table_args__ = (
        Index(
            "uq_single_platform_org",
            "type",
            unique=True,
            postgresql_where=text("type = 'platform'"),
        ),
        Index("idx_organizations_domains", "domains", postgresql_using="gin"),
    )

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    name: Mapped[str] = mapped_column(String(255), nullable=False)
    slug: Mapped[str] = mapped_column(String(100), unique=True, nullable=False)
    type: Mapped[str] = mapped_column(String(50), nullable=False)  # 'platform', 'university', 'company', 'other'
    status: Mapped[str] = mapped_column(String(50), default="active", server_default="active", nullable=False)
    domains: Mapped[list[str]] = mapped_column(JSONB, default=list, server_default=text("'[]'::jsonb"), nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())

    @property
    def is_platform(self) -> bool:
        return self.type == "platform"

    memberships: Mapped[list["OrganizationMembership"]] = relationship("OrganizationMembership", back_populates="organization", cascade="all, delete-orphan")
    cohorts: Mapped[list["Cohort"]] = relationship("Cohort", back_populates="organization", cascade="all, delete-orphan")
    learning_paths: Mapped[list["LearningPath"]] = relationship("LearningPath", back_populates="organization", cascade="all, delete-orphan")


class OrganizationMembership(Base):
    __tablename__ = "organization_memberships"
    __table_args__ = (
        UniqueConstraint("id", "organization_id", name="uq_organization_memberships_id_org"),
        Index("idx_org_memberships_user", "user_id"),
        Index("idx_org_memberships_role_id", "role_id"),
        Index(
            "uq_org_active_membership",
            "organization_id",
            "user_id",
            unique=True,
            postgresql_where=text("status != 'removed'"),
        ),
    )

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    organization_id: Mapped[int] = mapped_column(Integer, ForeignKey("organizations.id", ondelete="CASCADE"), nullable=False)
    user_id: Mapped[int] = mapped_column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    role_id: Mapped[int] = mapped_column(Integer, ForeignKey("roles.id", ondelete="RESTRICT"), nullable=False)
    status: Mapped[str] = mapped_column(String(50), default="active", server_default="active", nullable=False)
    total_xp: Mapped[int] = mapped_column(BigInteger, default=0, server_default="0", nullable=False)
    unverified_xp: Mapped[int] = mapped_column(BigInteger, default=0, server_default="0", nullable=False)
    joined_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    removed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())

    organization: Mapped["Organization"] = relationship("Organization", back_populates="memberships")
    user: Mapped["User"] = relationship("User", back_populates="memberships")
    role: Mapped["Role"] = relationship("Role")
    cohort_memberships: Mapped[list["CohortMembership"]] = relationship("CohortMembership", back_populates="membership", cascade="all, delete-orphan", overlaps="cohort,memberships")
    lab_progress: Mapped[list["LabProgress"]] = relationship("LabProgress", back_populates="membership", cascade="all, delete-orphan")
    section_progress: Mapped[list["SectionProgress"]] = relationship("SectionProgress", back_populates="membership", cascade="all, delete-orphan")


class AuditLog(Base):
    __tablename__ = "audit_logs"
    __table_args__ = (
        Index("idx_audit_logs_org_created", "organization_id", text("created_at DESC")),
        Index("idx_audit_logs_actor", "actor_user_id", text("created_at DESC")),
    )

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    organization_id: Mapped[int | None] = mapped_column(Integer, ForeignKey("organizations.id", ondelete="SET NULL"), nullable=True)
    actor_user_id: Mapped[int | None] = mapped_column(Integer, ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    action: Mapped[str] = mapped_column(String(100), nullable=False)
    entity_type: Mapped[str] = mapped_column(String(100), nullable=False)
    entity_id: Mapped[str | None] = mapped_column(String(100), nullable=True)
    metadata_: Mapped[dict] = mapped_column("metadata", JSONB, default=dict, server_default=text("'{}'::jsonb"), nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())

