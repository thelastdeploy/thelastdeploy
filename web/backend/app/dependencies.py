# web/backend/app/dependencies.py
# Compatibility barrel — prefer importing directly from app.core.*

from app.core import (
    bearer_scheme,
    get_current_organization,
    get_current_user,
    get_db,
    get_optional_session,
    get_optional_user,
    get_request_organization,
    has_org_permission,
    has_platform_permission,
    is_user_maintainer,
    is_user_platform_admin,
    require_any_permission,
    require_any_platform_permission,
    require_permission,
    require_platform_permission,
)

__all__ = [
    "bearer_scheme",
    "get_current_organization",
    "get_current_user",
    "get_db",
    "get_optional_session",
    "get_optional_user",
    "get_request_organization",
    "has_org_permission",
    "has_platform_permission",
    "is_user_maintainer",
    "is_user_platform_admin",
    "require_any_permission",
    "require_any_platform_permission",
    "require_permission",
    "require_platform_permission",
]
