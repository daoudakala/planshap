"""
Tables du module users :
- users            : identité et authentification
- user_roles       : rôles (multi-rôles)
- user_profiles    : informations de profil (écran Profil)
- user_interests   : centres d'intérêt (référence catalog.interests)
- refresh_tokens   : sessions (jetons opaques hachés, rotation)
"""

import uuid
from datetime import date, datetime

from sqlalchemy import (
    Boolean,
    Date,
    DateTime,
    ForeignKey,
    String,
    Text,
    UniqueConstraint,
    Uuid,
    func,
)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.enums import Language, UserRole, UserStatus, pg_enum
from app.core.models_base import Base, TimestampMixin, UUIDMixin


class User(UUIDMixin, TimestampMixin, Base):
    __tablename__ = "users"

    # Téléphone obligatoire (format E.164 : +2250700000000), e-mail facultatif
    phone: Mapped[str] = mapped_column(String(20), unique=True, index=True)
    email: Mapped[str | None] = mapped_column(String(255), unique=True, index=True)

    # Nullable : un compte créé via Google peut ne pas avoir de mot de passe
    password_hash: Mapped[str | None] = mapped_column(String(255))
    google_sub: Mapped[str | None] = mapped_column(String(255), unique=True)

    full_name: Mapped[str] = mapped_column(String(150))
    avatar_url: Mapped[str | None] = mapped_column(String(500))

    status: Mapped[UserStatus] = mapped_column(
        pg_enum(UserStatus, "user_status"),
        default=UserStatus.ACTIVE,
        server_default=UserStatus.ACTIVE.value,
    )

    phone_verified_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    email_verified_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    last_login_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))

    roles: Mapped[list["UserRoleAssignment"]] = relationship(
        back_populates="user",
        cascade="all, delete-orphan",
        lazy="selectin",
    )
    profile: Mapped["UserProfile"] = relationship(
        back_populates="user",
        cascade="all, delete-orphan",
        uselist=False,
        lazy="selectin",
    )

    @property
    def role_values(self) -> list[str]:
        return [r.role.value for r in self.roles]

    def has_role(self, *roles: UserRole) -> bool:
        owned = {r.role for r in self.roles}
        return any(role in owned for role in roles)


class UserRoleAssignment(UUIDMixin, Base):
    __tablename__ = "user_roles"
    __table_args__ = (UniqueConstraint("user_id", "role", name="uq_user_roles_user_role"),)

    user_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="CASCADE"), index=True
    )
    role: Mapped[UserRole] = mapped_column(pg_enum(UserRole, "user_role"))
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )

    user: Mapped[User] = relationship(back_populates="roles")


class UserProfile(TimestampMixin, Base):
    __tablename__ = "user_profiles"

    user_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="CASCADE"), primary_key=True
    )

    bio: Mapped[str | None] = mapped_column(Text)
    # Privacy by default : rien n'est public tant que l'utilisateur ne l'a pas coché
    bio_public: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false")

    # Pays en code ISO 3166-1 alpha-2 (les touristes peuvent venir de l'étranger)
    country_code: Mapped[str | None] = mapped_column(String(2))
    city_id: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("cities.id", ondelete="SET NULL")
    )
    commune_id: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("communes.id", ondelete="SET NULL")
    )
    neighborhood_id: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("neighborhoods.id", ondelete="SET NULL")
    )
    city_public: Mapped[bool] = mapped_column(Boolean, default=False, server_default="false")

    language: Mapped[Language] = mapped_column(
        pg_enum(Language, "language"),
        default=Language.FR,
        server_default=Language.FR.value,
    )
    # Facultative (minimisation des données, loi 2013-450) ; jamais exposée publiquement
    birth_date: Mapped[date | None] = mapped_column(Date)
    preferred_activities: Mapped[str | None] = mapped_column(Text)

    user: Mapped[User] = relationship(back_populates="profile")


class UserInterest(Base):
    __tablename__ = "user_interests"

    user_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="CASCADE"), primary_key=True
    )
    interest_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("interests.id", ondelete="CASCADE"), primary_key=True
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )


class RefreshToken(UUIDMixin, Base):
    __tablename__ = "refresh_tokens"

    user_id: Mapped[uuid.UUID] = mapped_column(
        Uuid, ForeignKey("users.id", ondelete="CASCADE"), index=True
    )
    token_hash: Mapped[str] = mapped_column(String(64), unique=True, index=True)
    expires_at: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    revoked_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))

    # Rotation : chaque refresh crée un nouveau jeton et révoque l'ancien.
    # Si un jeton déjà remplacé est réutilisé → vol probable → révocation de toute la chaîne.
    replaced_by_id: Mapped[uuid.UUID | None] = mapped_column(
        Uuid, ForeignKey("refresh_tokens.id", ondelete="SET NULL")
    )

    user_agent: Mapped[str | None] = mapped_column(String(500))
    ip_address: Mapped[str | None] = mapped_column(String(45))
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )