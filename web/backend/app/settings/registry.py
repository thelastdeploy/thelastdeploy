# web/backend/app/settings/registry.py

from dataclasses import dataclass
from enum import Enum
from typing import Any, Callable


class SettingType(str, Enum):
    BOOLEAN = "boolean"
    INTEGER = "integer"
    STRING = "string"
    LIST = "list"
    OBJECT = "object"


@dataclass(frozen=True)
class SettingDefinition:
    key: str
    data_type: SettingType
    default: Any
    category: str
    description: str
    validator: Callable[[Any], bool] | None = None
    allowed_values: list[Any] | None = None
    min_value: int | None = None
    max_value: int | None = None
    required_permission: str = "settings.manage"

    def validate(self, value: Any) -> tuple[bool, str | None]:
        """Validate a proposed value against this setting definition."""
        # 1. Type validation
        if self.data_type == SettingType.BOOLEAN:
            if not isinstance(value, bool):
                return False, f"Value for '{self.key}' must be a boolean (got {type(value).__name__})"
        elif self.data_type == SettingType.INTEGER:
            if not isinstance(value, int) or isinstance(value, bool):
                return False, f"Value for '{self.key}' must be an integer (got {type(value).__name__})"
            if self.min_value is not None and value < self.min_value:
                return False, f"Value for '{self.key}' cannot be less than {self.min_value}"
            if self.max_value is not None and value > self.max_value:
                return False, f"Value for '{self.key}' cannot be greater than {self.max_value}"
        elif self.data_type == SettingType.STRING:
            if not isinstance(value, str):
                return False, f"Value for '{self.key}' must be a string (got {type(value).__name__})"
            if self.allowed_values is not None and value not in self.allowed_values:
                return False, f"Value '{value}' is not allowed for '{self.key}'. Allowed: {self.allowed_values}"
        elif self.data_type == SettingType.LIST:
            if not isinstance(value, list):
                return False, f"Value for '{self.key}' must be a list (got {type(value).__name__})"
        elif self.data_type == SettingType.OBJECT:
            if not isinstance(value, dict):
                return False, f"Value for '{self.key}' must be a JSON object/dict (got {type(value).__name__})"

        # 2. Custom validator if defined
        if self.validator is not None:
            try:
                if not self.validator(value):
                    return False, f"Custom validation failed for '{self.key}'"
            except Exception as e:
                return False, f"Validation error for '{self.key}': {str(e)}"

        return True, None


def _validate_domain_list(value: Any) -> bool:
    """Validate that a list contains clean domain strings (e.g. 'apex.edu')."""
    if not isinstance(value, list):
        return False
    for item in value:
        if not isinstance(item, str):
            return False
        d = item.strip().lower()
        if not d or "@" in d or " " in d or "." not in d:
            return False
    return True


# Centralized registry of all supported code-defined settings
_SETTINGS_REGISTRY: dict[str, SettingDefinition] = {
    "content.show_unverified": SettingDefinition(
        key="content.show_unverified",
        data_type=SettingType.BOOLEAN,
        default=False,
        category="Content",
        description="Allow learners in the organization to discover and access unverified community modules.",
        required_permission="settings.content.manage",
    ),
    "content.allow_custom_modules": SettingDefinition(
        key="content.allow_custom_modules",
        data_type=SettingType.BOOLEAN,
        default=False,
        category="Content",
        description="Allow instructors/maintainers within the organization to author custom modules and labs.",
        required_permission="settings.content.manage",
    ),
    "security.enforce_domain_match": SettingDefinition(
        key="security.enforce_domain_match",
        data_type=SettingType.BOOLEAN,
        default=True,
        category="Security",
        description="Enforce that newly invited members must possess an email address ending in the organization's verified domain.",
        required_permission="settings.security.manage",
    ),
    "security.verified_domains": SettingDefinition(
        key="security.verified_domains",
        data_type=SettingType.LIST,
        default=[],
        category="Security",
        description="Verified email domains allowed for student self-signup and domain-matched approvals (e.g. apex.edu).",
        validator=_validate_domain_list,
        required_permission="settings.security.manage",
    ),
    "cohorts.max_active_cohorts": SettingDefinition(
        key="cohorts.max_active_cohorts",
        data_type=SettingType.INTEGER,
        default=5,
        min_value=1,
        max_value=500,
        category="Cohorts",
        description="Maximum number of active cohorts that can run concurrently within this organization.",
        required_permission="settings.cohorts.manage",
    ),
    "analytics.export_enabled": SettingDefinition(
        key="analytics.export_enabled",
        data_type=SettingType.BOOLEAN,
        default=False,
        category="Analytics",
        description="Allow organization administrators to export learner lab completion records and audit reports.",
        required_permission="settings.analytics.manage",
    ),
    "invitations.expiry_days": SettingDefinition(
        key="invitations.expiry_days",
        data_type=SettingType.INTEGER,
        default=7,
        category="Onboarding",
        description="Number of days before newly issued invitations expire (snapshot on creation).",
        required_permission="settings.onboarding.manage",
    ),
    "onboarding.access_approval_mode": SettingDefinition(
        key="onboarding.access_approval_mode",
        data_type=SettingType.STRING,
        default="automatic",
        allowed_values=["automatic", "manual"],
        category="Onboarding",
        description="Approval mode for domain-based access requests ('automatic' or 'manual').",
        required_permission="settings.onboarding.manage",
    ),
    "cohorts.invitations_enabled": SettingDefinition(
        key="cohorts.invitations_enabled",
        data_type=SettingType.BOOLEAN,
        default=True,
        category="Cohorts",
        description="Whether direct cohort invitations are permitted in this organization.",
        required_permission="settings.cohorts.manage",
    ),
    "learning_paths.default_visibility": SettingDefinition(
        key="learning_paths.default_visibility",
        data_type=SettingType.STRING,
        default="public",
        allowed_values=["public", "private"],
        category="Learning Paths",
        description="Default visibility ('public' or 'private') for newly created learning paths.",
        required_permission="settings.learning_paths.manage",
    ),
    "content.learner_scope": SettingDefinition(
        key="content.learner_scope",
        data_type=SettingType.STRING,
        default="all_active",
        allowed_values=["all_active", "enrolled_cohorts"],
        category="Content",
        description="Controls which active org modules and learning paths learners can access ('all_active' or 'enrolled_cohorts').",
        required_permission="settings.content.manage",
    ),
    "cohorts.learner_visibility": SettingDefinition(
        key="cohorts.learner_visibility",
        data_type=SettingType.STRING,
        default="all_active",
        allowed_values=["all_active", "enrolled_only"],
        category="Cohorts",
        description="Controls whether learners see all active org cohorts ('all_active') or only cohorts they are enrolled in ('enrolled_only').",
        required_permission="settings.cohorts.manage",
    ),
    "cohorts.enrollment_approval_mode": SettingDefinition(
        key="cohorts.enrollment_approval_mode",
        data_type=SettingType.STRING,
        default="manual",
        allowed_values=["automatic", "manual"],
        category="Cohorts",
        description="Approval mode when org members apply to enroll in a cohort ('automatic' or 'manual').",
        required_permission="settings.cohorts.manage",
    ),
}


def get_setting_definition(key: str) -> SettingDefinition | None:
    """Retrieve a setting definition from the registry by key."""
    return _SETTINGS_REGISTRY.get(key)


def get_all_setting_definitions() -> list[SettingDefinition]:
    """Retrieve all code-defined setting definitions."""
    return list(_SETTINGS_REGISTRY.values())


def is_registered_setting(key: str) -> bool:
    """Check if a setting key exists in the registry."""
    return key in _SETTINGS_REGISTRY


# Default settings enabled based on organization tier (Subscription entitlement boundary)
TIER_DEFAULT_SETTINGS: dict[str, set[str]] = {
    "free": {
        "content.show_unverified",
        "content.learner_scope",
        "security.enforce_domain_match",
        "security.verified_domains",
        "cohorts.max_active_cohorts",
        "invitations.expiry_days",
        "onboarding.access_approval_mode",
        "cohorts.invitations_enabled",
        "cohorts.learner_visibility",
        "cohorts.enrollment_approval_mode",
        "learning_paths.default_visibility",
    },
    "starter": {
        "content.show_unverified",
        "content.allow_custom_modules",
        "content.learner_scope",
        "security.enforce_domain_match",
        "security.verified_domains",
        "cohorts.max_active_cohorts",
        "invitations.expiry_days",
        "onboarding.access_approval_mode",
        "cohorts.invitations_enabled",
        "cohorts.learner_visibility",
        "cohorts.enrollment_approval_mode",
        "learning_paths.default_visibility",
    },
    "enterprise": {
        "content.show_unverified",
        "content.allow_custom_modules",
        "content.learner_scope",
        "security.enforce_domain_match",
        "security.verified_domains",
        "cohorts.max_active_cohorts",
        "analytics.export_enabled",
        "invitations.expiry_days",
        "onboarding.access_approval_mode",
        "cohorts.invitations_enabled",
        "cohorts.learner_visibility",
        "cohorts.enrollment_approval_mode",
        "learning_paths.default_visibility",
    },
}


def get_tier_eligible_settings(tier: str) -> set[str]:
    """Determine which settings are eligible by default for an organization tier."""
    return TIER_DEFAULT_SETTINGS.get(tier.lower(), TIER_DEFAULT_SETTINGS["free"])

