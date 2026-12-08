# web/backend/app/services/email/__init__.py

from app.services.email.service import (
    deliver_email,
    send_invitation_email,
    send_reset_password_email,
    send_verification_email,
)
from app.services.email.transports import (
    send_email_via_resend,
    send_email_via_smtp,
)

__all__ = [
    "deliver_email",
    "send_email_via_resend",
    "send_email_via_smtp",
    "send_invitation_email",
    "send_reset_password_email",
    "send_verification_email",
]

