# web/backend/app/services/email/service.py

from datetime import datetime
from fastapi import BackgroundTasks

from app.config import settings
from app.services.email.templates import (
    build_invitation_email,
    build_reset_password_email,
    build_verification_email,
)
from app.services.email.transports import (
    log_email_to_console,
    send_email_via_resend,
    send_email_via_smtp,
)


async def deliver_email(to_email: str, subject: str, html_content: str) -> None:
    """
    Deliver an email using the environment-appropriate transport:
    - Production (non-development) with RESEND_API_KEY -> Resend API
    - Development with SMTP_HOST -> Mailpit SMTP (no console dump unless SMTP fails)
    - Fallback -> console log if primary transport fails or none is configured
    """
    is_dev = settings.ENVIRONMENT.lower() == "development"

    if not is_dev and settings.RESEND_API_KEY:
        if await send_email_via_resend(to_email, subject, html_content):
            return
    elif settings.SMTP_HOST:
        if await send_email_via_smtp(to_email, subject, html_content):
            return
    elif settings.RESEND_API_KEY:
        if await send_email_via_resend(to_email, subject, html_content):
            return

    if is_dev:
        log_email_to_console(to_email, subject, html_content)


def send_verification_email(email: str, token: str, background_tasks: BackgroundTasks) -> None:
    """Queue a verification email via BackgroundTasks."""
    subject, html_content = build_verification_email(token)
    background_tasks.add_task(deliver_email, email, subject, html_content)


def send_reset_password_email(email: str, token: str, background_tasks: BackgroundTasks) -> None:
    """Queue a password reset email via BackgroundTasks."""
    subject, html_content = build_reset_password_email(token)
    background_tasks.add_task(deliver_email, email, subject, html_content)


def send_invitation_email(
    email: str,
    org_name: str,
    invite_url: str,
    invite_code: str | None,
    cohort_name: str | None,
    expires_at: datetime,
    background_tasks: BackgroundTasks,
) -> None:
    """Queue an organization/cohort invitation email via BackgroundTasks."""
    subject, html_content = build_invitation_email(
        org_name=org_name,
        invite_url=invite_url,
        invite_code=invite_code,
        cohort_name=cohort_name,
        expires_at=expires_at,
    )
    background_tasks.add_task(deliver_email, email, subject, html_content)

