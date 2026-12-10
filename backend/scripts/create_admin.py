"""
Crée (ou met à jour) le premier administrateur à partir du .env :
FIRST_ADMIN_EMAIL, FIRST_ADMIN_PHONE, FIRST_ADMIN_PASSWORD.

Rôles attribués : user + admin + super_admin.
Idempotent : si un compte existe déjà avec ce téléphone ou cet e-mail,
on lui ajoute les rôles manquants et on réinitialise le mot de passe.

Usage (depuis backend/) : python scripts/create_admin.py
"""

import asyncio
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from sqlalchemy import or_, select  # noqa: E402

import app.db.registry  # noqa: E402,F401
from app.core.config import settings  # noqa: E402
from app.core.database import async_session_factory, dispose_engine  # noqa: E402
from app.core.enums import UserRole, UserStatus  # noqa: E402
from app.core.security import hash_password  # noqa: E402
from app.core.utils import utcnow  # noqa: E402
from app.modules.users.models import User, UserProfile, UserRoleAssignment  # noqa: E402
from app.modules.users.schemas import (  # noqa: E402
    check_password_strength,
    normalize_email,
    normalize_phone,
)

ADMIN_ROLES = (UserRole.USER, UserRole.ADMIN, UserRole.SUPER_ADMIN)


def _read_settings() -> tuple[str, str | None, str]:
    if not settings.FIRST_ADMIN_PHONE or not settings.FIRST_ADMIN_PASSWORD:
        sys.exit("FIRST_ADMIN_PHONE et FIRST_ADMIN_PASSWORD doivent être définis dans .env")
    if settings.FIRST_ADMIN_PASSWORD == "change-me" or len(settings.FIRST_ADMIN_PASSWORD) < 8:
        sys.exit("FIRST_ADMIN_PASSWORD : choisissez un vrai mot de passe (8 caractères minimum)")
    try:
        phone = normalize_phone(settings.FIRST_ADMIN_PHONE)
        password = check_password_strength(settings.FIRST_ADMIN_PASSWORD)
    except ValueError as exc:
        sys.exit(f"Configuration invalide : {exc}")
    email = normalize_email(settings.FIRST_ADMIN_EMAIL) if settings.FIRST_ADMIN_EMAIL else None
    return phone, email, password


async def main() -> None:
    phone, email, password = _read_settings()

    async with async_session_factory() as db:
        conditions = [User.phone == phone]
        if email:
            conditions.append(User.email == email)
        user = await db.scalar(select(User).where(or_(*conditions)))

        if user is None:
            user = User(
                full_name="Administrateur PLAN SHAP",
                phone=phone,
                email=email,
                password_hash=hash_password(password),
                status=UserStatus.ACTIVE,
                phone_verified_at=utcnow(),
                email_verified_at=utcnow() if email else None,
            )
            user.roles = [UserRoleAssignment(role=r) for r in ADMIN_ROLES]
            user.profile = UserProfile()
            db.add(user)
            action = "créé"
        else:
            owned = {r.role for r in user.roles}
            for role in ADMIN_ROLES:
                if role not in owned:
                    user.roles.append(UserRoleAssignment(role=role))
            user.password_hash = hash_password(password)
            user.status = UserStatus.ACTIVE
            action = "mis à jour"

        await db.commit()
        print(f"Administrateur {action} : {user.phone} / {user.email or '(sans e-mail)'}")

    await dispose_engine()


if __name__ == "__main__":
    asyncio.run(main())