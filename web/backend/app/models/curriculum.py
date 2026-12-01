# web/backend/app/models/curriculum.py

from datetime import datetime
from typing import TYPE_CHECKING
from sqlalchemy import DateTime, ForeignKey, Index, Integer, JSON, String, Text, UniqueConstraint, func, text
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column, relationship
from app.database import Base

if TYPE_CHECKING:
    from app.models.org import Organization, OrganizationMembership
    from app.models.user import User


class Module(Base):
    __tablename__ = "modules"
    __table_args__ = (
        Index("idx_modules_owner", "owner_organization_id"),
        Index("idx_modules_sections", "sections", postgresql_using="gin"),
    )

    id: Mapped[str] = mapped_column(String(100), primary_key=True)
    owner_organization_id: Mapped[int] = mapped_column(Integer, ForeignKey("organizations.id", ondelete="CASCADE"), primary_key=True, nullable=False)
    title: Mapped[str] = mapped_column(String(255), nullable=False)
    description: Mapped[str | None] = mapped_column(Text, nullable=True)
    topic: Mapped[str | None] = mapped_column(String(50), nullable=True)
    difficulty: Mapped[str | None] = mapped_column(String(20), nullable=True)
    estimated_minutes: Mapped[int | None] = mapped_column(Integer, nullable=True)
    version: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    total_xp: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    sections: Mapped[list[str]] = mapped_column(JSONB, default=list, server_default=text("'[]'::jsonb"), nullable=False)
    shared_seed: Mapped[list[str] | None] = mapped_column(JSON, nullable=True)
    author_id: Mapped[int | None] = mapped_column(Integer, ForeignKey("users.id"), nullable=True)
    updated_by: Mapped[int | None] = mapped_column(Integer, ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    status: Mapped[str] = mapped_column(String(32), default="draft", server_default="draft", nullable=False)
    content_hash: Mapped[str | None] = mapped_column(String(64), nullable=True)
    submitted_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())

    owner_organization: Mapped["Organization"] = relationship("Organization")
    author: Mapped["User | None"] = relationship("User", foreign_keys=[author_id])

    @property
    def total_sections(self) -> int:
        return len(self.sections or [])


class Section(Base):
    __tablename__ = "sections"
    __table_args__ = (
        Index("idx_sections_owner", "owner_organization_id"),
        Index("idx_sections_labs", "labs", postgresql_using="gin"),
    )

    id: Mapped[str] = mapped_column(String(100), primary_key=True)
    owner_organization_id: Mapped[int] = mapped_column(Integer, ForeignKey("organizations.id", ondelete="CASCADE"), primary_key=True, nullable=False)
    title: Mapped[str] = mapped_column(String(255), nullable=False)
    xp: Mapped[int] = mapped_column(Integer, default=10)
    content: Mapped[str | None] = mapped_column(Text, nullable=True)
    content_hash: Mapped[str | None] = mapped_column(String(64), nullable=True)
    labs: Mapped[list[str]] = mapped_column(JSONB, default=list, server_default=text("'[]'::jsonb"), nullable=False)
    version: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    created_by: Mapped[int | None] = mapped_column(Integer, ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())

    owner_organization: Mapped["Organization"] = relationship("Organization")


class Lab(Base):
    __tablename__ = "labs"
    __table_args__ = (
        Index("idx_labs_owner", "owner_organization_id"),
    )

    id: Mapped[str] = mapped_column(String(100), primary_key=True)  # globally unique
    owner_organization_id: Mapped[int] = mapped_column(Integer, ForeignKey("organizations.id", ondelete="CASCADE"), primary_key=True, nullable=False)
    title: Mapped[str] = mapped_column(String(255), nullable=False)
    xp: Mapped[int] = mapped_column(Integer, default=0)
    estimated_minutes: Mapped[int | None] = mapped_column(Integer, nullable=True)
    environment_profile: Mapped[str] = mapped_column(String(50), default="tld-ubuntu", server_default="tld-ubuntu", nullable=False)
    content_hash: Mapped[str | None] = mapped_column(String(64), nullable=True)
    seed_commands: Mapped[str | None] = mapped_column(Text, nullable=True)
    version: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    validator_hash: Mapped[str | None] = mapped_column(String(64), nullable=True)
    validator_script: Mapped[str | None] = mapped_column(Text, nullable=True)
    created_by: Mapped[int | None] = mapped_column(Integer, ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())

    owner_organization: Mapped["Organization"] = relationship("Organization")


class LabProgress(Base):
    """Tracks completion of individual labs per organization membership."""
    __tablename__ = "lab_progress"
    __table_args__ = (
        UniqueConstraint("organization_membership_id", "lab_id", name="uq_lab_progress_membership_lab"),
    )

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    organization_membership_id: Mapped[int] = mapped_column(Integer, ForeignKey("organization_memberships.id", ondelete="CASCADE"), index=True, nullable=False)
    lab_id: Mapped[str] = mapped_column(String(100), index=True, nullable=False)
    xp_awarded: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())

    membership: Mapped["OrganizationMembership"] = relationship("OrganizationMembership", back_populates="lab_progress")


class SectionProgress(Base):
    """Tracks completion of sections per organization membership."""
    __tablename__ = "section_progress"
    __table_args__ = (
        UniqueConstraint("organization_membership_id", "section_id", name="uq_section_progress_membership_section"),
    )

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    organization_membership_id: Mapped[int] = mapped_column(Integer, ForeignKey("organization_memberships.id", ondelete="CASCADE"), index=True, nullable=False)
    section_id: Mapped[str] = mapped_column(String(100), index=True, nullable=False)
    xp_awarded: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())

    membership: Mapped["OrganizationMembership"] = relationship("OrganizationMembership", back_populates="section_progress")

