# web/backend/app/email.py
"""Backward-compatible re-export of app.services.email."""

from app.services.email import (
    deliver_email,
    send_email_via_resend,
    send_email_via_smtp,
    send_invitation_email,
    send_reset_password_email,
    send_verification_email,
)

__all__ = [
    "deliver_email",
    "send_email_via_resend",
    "send_email_via_smtp",
    "send_invitation_email",
    "send_reset_password_email",
    "send_verification_email",
]
