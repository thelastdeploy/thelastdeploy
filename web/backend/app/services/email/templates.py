# web/backend/app/services/email/templates.py

from datetime import datetime

from app.config import settings


def wrap_email_template(title: str, content_html: str) -> str:
    """Wrap HTML body content in the standard The Last Deploy email shell."""
    current_year = datetime.now().year
    return f"""
    <!DOCTYPE html>
    <html>
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>{title}</title>
    </head>
    <body style="margin: 0; padding: 0; background-color: #f6f9fc; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;">
        <table border="0" cellpadding="0" cellspacing="0" width="100%" style="background-color: #f6f9fc; padding: 40px 10px;">
            <tr>
                <td align="center">
                    <table border="0" cellpadding="0" cellspacing="0" width="100%" style="max-width: 550px; background-color: #ffffff; border: 1px solid #e2e8f0; border-radius: 16px; overflow: hidden; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05), 0 2px 4px -1px rgba(0,0,0,0.03);">
                        <tr>
                            <td style="background: linear-gradient(135deg, #10b981 0%, #059669 100%); height: 6px;"></td>
                        </tr>
                        <tr>
                            <td style="padding: 40px 32px;">
                                <table border="0" cellpadding="0" cellspacing="0" width="100%">
                                    <tr>
                                        <td style="padding-bottom: 24px; border-bottom: 1px solid #f1f5f9;">
                                            <span style="font-size: 20px; font-weight: 800; letter-spacing: -0.5px; color: #0f172a;">The Last Deploy</span>
                                        </td>
                                    </tr>
                                </table>
                                <table border="0" cellpadding="0" cellspacing="0" width="100%" style="padding-top: 32px;">
                                    <tr>
                                        <td>
                                            {content_html}
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td style="background-color: #f8fafc; padding: 24px 32px; border-top: 1px solid #e2e8f0; text-align: center;">
                                <p style="margin: 0; font-size: 12px; color: #64748b; line-height: 1.5;">
                                    You received this email because you registered or requested a password change on <a href="{settings.FRONTEND_URL}" style="color: #10b981; text-decoration: none; font-weight: 600;">The Last Deploy</a>.
                                </p>
                                <p style="margin: 8px 0 0 0; font-size: 12px; color: #94a3b8;">
                                    &copy; {current_year} The Last Deploy. All rights reserved.
                                </p>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </body>
    </html>
    """


def build_verification_email(token: str) -> tuple[str, str]:
    """Return (subject, html_content) for account email verification."""
    verify_url = f"{settings.FRONTEND_URL}/verify-email?token={token}"
    subject = "Verify Your The Last Deploy Account"
    body_html = f"""
    <h2 style="margin-top: 0; margin-bottom: 16px; font-size: 22px; font-weight: 700; color: #0f172a; line-height: 1.3;">Welcome to The Last Deploy!</h2>
    <p style="margin: 0 0 24px 0; font-size: 15px; line-height: 1.6; color: #475569;">
        Please verify your email address to activate your account and start your DevOps practicing journey:
    </p>
    <p style="margin: 0 0 24px 0; text-align: center;">
        <a href="{verify_url}" style="display: inline-block; background-color: #10b981; color: #ffffff; padding: 12px 28px; text-decoration: none; border-radius: 8px; font-weight: 600; font-size: 15px; box-shadow: 0 4px 6px -1px rgba(16, 185, 129, 0.2);">
            Verify Email Address
        </a>
    </p>
    <p style="margin: 0 0 8px 0; font-size: 13px; color: #64748b;">
        If the button above does not work, copy and paste this link into your browser:
    </p>
    <p style="margin: 0 0 24px 0; font-size: 13px; word-break: break-all;">
        <a href="{verify_url}" style="color: #10b981; text-decoration: underline;">{verify_url}</a>
    </p>
    <p style="margin: 0; font-size: 15px; color: #475569; line-height: 1.6;">
        Happy learning,<br>
        <strong>The Last Deploy Team</strong>
    </p>
    """
    return subject, wrap_email_template(subject, body_html)


def build_reset_password_email(token: str) -> tuple[str, str]:
    """Return (subject, html_content) for password reset."""
    reset_url = f"{settings.FRONTEND_URL}/reset-password?token={token}"
    subject = "Reset Your The Last Deploy Password"
    body_html = f"""
    <h2 style="margin-top: 0; margin-bottom: 16px; font-size: 22px; font-weight: 700; color: #0f172a; line-height: 1.3;">Password Reset Request</h2>
    <p style="margin: 0 0 24px 0; font-size: 15px; line-height: 1.6; color: #475569;">
        You recently requested to reset your password for your The Last Deploy account. Click the button below to choose a new one:
    </p>
    <p style="margin: 0 0 24px 0; text-align: center;">
        <a href="{reset_url}" style="display: inline-block; background-color: #10b981; color: #ffffff; padding: 12px 28px; text-decoration: none; border-radius: 8px; font-weight: 600; font-size: 15px; box-shadow: 0 4px 6px -1px rgba(16, 185, 129, 0.2);">
            Reset Password
        </a>
    </p>
    <p style="margin: 0 0 12px 0; font-size: 14px; color: #e11d48; font-weight: 500;">
        Note: This link will expire in 15 minutes.
    </p>
    <p style="margin: 0 0 8px 0; font-size: 13px; color: #64748b;">
        If you did not request this, you can safely ignore this email.
    </p>
    <p style="margin: 0 0 8px 0; font-size: 13px; color: #64748b;">
        If the button above does not work, copy and paste this link into your browser:
    </p>
    <p style="margin: 0 0 24px 0; font-size: 13px; word-break: break-all;">
        <a href="{reset_url}" style="color: #10b981; text-decoration: underline;">{reset_url}</a>
    </p>
    <p style="margin: 0; font-size: 15px; color: #475569; line-height: 1.6;">
        Thanks,<br>
        <strong>The Last Deploy Team</strong>
    </p>
    """
    return subject, wrap_email_template(subject, body_html)


def build_invitation_email(
    org_name: str,
    invite_url: str,
    invite_code: str | None,
    cohort_name: str | None,
    expires_at: datetime,
) -> tuple[str, str]:
    """Return (subject, html_content) for an organization/cohort invitation."""
    subject = f"You're invited to join {org_name} on The Last Deploy"
    if cohort_name:
        subject = f"You're invited to join {cohort_name} at {org_name} on The Last Deploy"

    cohort_text = (
        f"<p style='margin: 0 0 16px 0; font-size: 15px; color: #475569;'>Cohort: <strong>{cohort_name}</strong></p>"
        if cohort_name
        else ""
    )
    code_join_url = f"{invite_url.split('?')[0]}?code={invite_code}" if invite_code else invite_url
    code_text = (
        f"""
    <div style="background-color: #f1f5f9; border: 1px solid #e2e8f0; padding: 16px; margin: 20px 0; text-align: center;">
        <span style="font-size: 12px; text-transform: uppercase; letter-spacing: 0.06em; color: #64748b; display: block; margin-bottom: 8px;">Your Invitation Code</span>
        <strong style="font-size: 20px; font-family: monospace; letter-spacing: 2px; color: #0f172a; user-select: all; -webkit-user-select: all;">{invite_code}</strong>
        <div style="margin-top: 10px;">
            <a href="{code_join_url}" style="font-size: 12px; font-family: monospace; color: #059669; text-decoration: none; border: 1px solid #a7f3d0; background-color: #ecfdf5; padding: 4px 10px; display: inline-block;">
                Enter Code on Join Page &rarr;
            </a>
        </div>
    </div>
    """
        if invite_code
        else ""
    )
    expiry_str = expires_at.strftime("%B %d, %Y at %H:%M UTC")

    body_html = f"""
    <h2 style="margin-top: 0; margin-bottom: 16px; font-size: 22px; font-weight: 700; color: #0f172a; line-height: 1.3;">You've Been Invited!</h2>
    <p style="margin: 0 0 16px 0; font-size: 15px; line-height: 1.6; color: #475569;">
        You have been invited to join <strong>{org_name}</strong> on The Last Deploy.
    </p>
    {cohort_text}
    <p style="margin: 0 0 24px 0; text-align: center;">
        <a href="{invite_url}" style="display: inline-block; background-color: #10b981; color: #ffffff; padding: 12px 28px; text-decoration: none; border-radius: 8px; font-weight: 600; font-size: 15px; box-shadow: 0 4px 6px -1px rgba(16, 185, 129, 0.2);">
            Accept Invitation
        </a>
    </p>
    {code_text}
    <p style="margin: 0 0 12px 0; font-size: 13px; color: #64748b;">
        This invitation expires on <strong>{expiry_str}</strong>.
    </p>
    <p style="margin: 0 0 8px 0; font-size: 13px; color: #64748b;">
        If the button above does not work, copy and paste this link into your browser:
    </p>
    <p style="margin: 0 0 24px 0; font-size: 13px; word-break: break-all;">
        <a href="{invite_url}" style="color: #10b981; text-decoration: underline;">{invite_url}</a>
    </p>
    <p style="margin: 0; font-size: 15px; color: #475569; line-height: 1.6;">
        Welcome aboard,<br>
        <strong>The Last Deploy Team</strong>
    </p>
    """
    return subject, wrap_email_template(subject, body_html)

