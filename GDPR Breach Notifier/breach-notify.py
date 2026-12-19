import argparse
import os
import smtplib
from datetime import datetime
from email.message import EmailMessage


def notify_authorities(affected_individuals: int, nature: str, measures: str):
    sender = os.environ["SMTP_USER"]  # e.g. alerts@company.com
    recipient = os.environ["DPO_AUTHORITY_EMAIL"]  # your supervisory authority's address

    message = EmailMessage()
    message["Subject"] = "GDPR Breach Notification"
    message["From"] = sender
    message["To"] = recipient
    message.set_content(
        f"Nature of breach: {nature}\n"
        f"Date: {datetime.now().strftime('%Y-%m-%d')}\n"
        f"Affected individuals: {affected_individuals}\n"
        f"Measures taken: {measures}\n"
    )

    with smtplib.SMTP(os.getenv("SMTP_HOST", "smtp.office365.com"), 587, timeout=30) as server:
        server.starttls()
        server.login(sender, os.environ["SMTP_PASS"])
        server.send_message(message)


if __name__ == "__main__":
    # Sending a breach notification to a regulator is a legal act, so it is
    # never done without an explicit --confirm and real incident details.
    parser = argparse.ArgumentParser(description="Send a GDPR breach notification")
    parser.add_argument("--affected", type=int, required=True, help="number of affected individuals")
    parser.add_argument("--nature", default="Unauthorized AI model access")
    parser.add_argument("--measures", default="Model isolation & key rotation")
    parser.add_argument("--confirm", action="store_true", help="actually send the email")
    args = parser.parse_args()
    if not args.confirm:
        parser.error("refusing to send without --confirm")
    notify_authorities(args.affected, args.nature, args.measures)
    print("Notification sent.")
