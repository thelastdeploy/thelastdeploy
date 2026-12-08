# web/backend/app/services/email/transports.py

import asyncio
import logging
import smtplib
from email.mime.text import MIMEText

import httpx

from app.config import settings

logger = logging.getLogger("app.email")


async def send_email_via_resend(to_email: str, subject: str, html_content: str) -> bool:
    """Send an HTML email via the Resend HTTP API. Returns True on success."""
    if not settings.RESEND_API_KEY:
        logger.warning(f"RESEND_API_KEY is not set. Cannot send email to {to_email}.")
        return False

    url = "https://api.resend.com/emails"
    headers = {
        "Authorization": f"Bearer {settings.RESEND_API_KEY}",
        "Content-Type": "application/json",
    }
    payload = {
        "from": settings.MAIL_FROM,
        "to": [to_email],
        "subject": subject,
        "html": html_content,
    }

    try:
        async with httpx.AsyncClient() as client:
            response = await client.post(url, headers=headers, json=payload, timeout=10.0)
            if response.status_code not in (200, 201):
                logger.error(
                    f"Failed to send email to {to_email} via Resend. "
                    f"Status code: {response.status_code}, Response: {response.text}"
                )
                return False
            logger.info(f"Successfully sent email to {to_email} via Resend.")
            return True
    except Exception as e:
        logger.error(f"Error calling Resend API to send email to {to_email}: {e}")
        return False


def _send_smtp_sync(to_email: str, subject: str, html_content: str) -> None:
    """Synchronously send an HTML email via the configured SMTP server."""
    msg = MIMEText(html_content, "html", "utf-8")
    msg["Subject"] = subject
    msg["From"] = settings.MAIL_FROM
    msg["To"] = to_email
    with smtplib.SMTP(settings.SMTP_HOST, settings.SMTP_PORT, timeout=10) as client:
        client.sendmail(settings.MAIL_FROM, [to_email], msg.as_string())


async def send_email_via_smtp(to_email: str, subject: str, html_content: str) -> bool:
    """Send an HTML email via SMTP (e.g. local Mailpit in development). Returns True on success."""
    if not settings.SMTP_HOST:
        return False
    try:
        await asyncio.to_thread(_send_smtp_sync, to_email, subject, html_content)
        logger.info(f"Successfully sent email to {to_email} via SMTP ({settings.SMTP_HOST}:{settings.SMTP_PORT}).")
        return True
    except Exception as e:
        logger.error(f"Error sending email to {to_email} via SMTP ({settings.SMTP_HOST}:{settings.SMTP_PORT}): {e}")
        return False


def log_email_to_console(to_email: str, subject: str, html_content: str) -> None:
    """Fallback console logger when no email transport succeeds or is configured."""
    border = "=" * 80
    print(border)
    print(f"[{settings.ENVIRONMENT.upper()} EMAIL FALLBACK-LOG]")
    print(f"From:    {settings.MAIL_FROM}")
    print(f"To:      {to_email}")
    print(f"Subject: {subject}")
    print("-" * 80)
    print(html_content)
    print(border)

