"""
Configuration centralisée de l'application.

Toutes les variables sont lues depuis l'environnement (ou le fichier .env).
Les noms des champs correspondent exactement à ceux de .env.example.
"""

from functools import lru_cache
from typing import Literal

from pydantic import field_validator, model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

INSECURE_DEFAULT = "change-me"


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )

    # --- Application ---
    APP_NAME: str = "PLAN SHAP API"
    APP_ENV: Literal["local", "test", "production"] = "local"
    DEBUG: bool = False
    API_V1_PREFIX: str = "/api/v1"
    DEFAULT_TIMEZONE: str = "Africa/Abidjan"
    PUBLIC_WEB_URL: str = "http://localhost:3000"
    CORS_ORIGINS: str = ""

    # --- Base de données ---
    DATABASE_URL: str
    DATABASE_ECHO: bool = False

    # --- Redis ---
    REDIS_URL: str = "redis://localhost:6379/0"

    # --- JWT ---
    JWT_SECRET_KEY: str = INSECURE_DEFAULT
    JWT_ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 15
    REFRESH_TOKEN_EXPIRE_DAYS: int = 30

    # --- Refresh token du dashboard Web (cookie HttpOnly ; les apps mobiles gardent le corps) ---
    REFRESH_COOKIE_NAME: str = "planshap_refresh"
    REFRESH_COOKIE_SECURE: bool = True      # les navigateurs l'acceptent aussi sur http://localhost
    REFRESH_COOKIE_DOMAIN: str = ""         # vide = hôte de l'API seulement (recommandé)

    # --- Signature des QR codes ---
    QR_SIGNING_PRIVATE_KEY: str = ""
    QR_SIGNING_PUBLIC_KEY: str = ""

    # --- Google Sign-In ---
    GOOGLE_CLIENT_IDS: str = ""

    # --- Stockage objet ---
    STORAGE_ENDPOINT_URL: str = ""
    STORAGE_REGION: str = "auto"
    STORAGE_ACCESS_KEY: str = ""
    STORAGE_SECRET_KEY: str = ""
    STORAGE_BUCKET: str = "planshap-media"
    STORAGE_PUBLIC_BASE_URL: str = ""
    STORAGE_UPLOAD_URL_EXPIRE_SECONDS: int = 600

    # --- Paiement ---
    PAYMENT_PROVIDER: str = "mock"
    PAYMENT_WEBHOOK_SECRET: str = INSECURE_DEFAULT
    PAYMENT_RETURN_URL: str = "planshap://payment/return"
    ORDER_EXPIRATION_MINUTES: int = 15

    # --- Finance ---
    FUNDS_HOLD_HOURS: int = 0           # délai après la fin d'un événement avant que les fonds soient disponibles 48h par exemple
    MIN_WITHDRAWAL_AMOUNT: int = 5000    # FCFA
    REFUND_RETURNS_COMMISSION: bool = True  # PLAN SHAP rend sa commission sur une vente remboursée


    # --- Notifications push ---
    FIREBASE_CREDENTIALS_FILE: str = ""

    # --- Tâches de fond ---
    TASKS_INLINE: bool = True

    # --- Limitation de débit (requêtes / minute) ---
    RATE_LIMIT_LOGIN: int = 5
    RATE_LIMIT_PAYMENT: int = 10
    RATE_LIMIT_SCAN: int = 120

    # --- Premier administrateur ---
    FIRST_ADMIN_EMAIL: str = ""
    FIRST_ADMIN_PHONE: str = ""
    FIRST_ADMIN_PASSWORD: str = ""

    # ------------------------------------------------------------------
    # Validations
    # ------------------------------------------------------------------

    @field_validator("DATABASE_URL")
    @classmethod
    def force_asyncpg_driver(cls, value: str) -> str:
        """Render fournit postgres:// ou postgresql:// : on force le driver asyncpg."""
        if value.startswith("postgres://"):
            value = value.replace("postgres://", "postgresql://", 1)
        if value.startswith("postgresql://"):
            value = value.replace("postgresql://", "postgresql+asyncpg://", 1)
        return value

    @model_validator(mode="after")
    def check_production_secrets(self) -> "Settings":
        """En production, refuser de démarrer avec des secrets par défaut ou vides."""
        if self.APP_ENV != "production":
            return self

        errors: list[str] = []
        if self.JWT_SECRET_KEY in ("", INSECURE_DEFAULT) or len(self.JWT_SECRET_KEY) < 32:
            errors.append("JWT_SECRET_KEY doit être défini (32 caractères minimum)")
        if self.PAYMENT_WEBHOOK_SECRET in ("", INSECURE_DEFAULT):
            errors.append("PAYMENT_WEBHOOK_SECRET doit être défini")
        if not self.QR_SIGNING_PRIVATE_KEY or not self.QR_SIGNING_PUBLIC_KEY:
            errors.append("QR_SIGNING_PRIVATE_KEY et QR_SIGNING_PUBLIC_KEY doivent être définies")
        if self.DEBUG:
            errors.append("DEBUG doit être à false")
        if self.PAYMENT_PROVIDER == "mock":
            errors.append("PAYMENT_PROVIDER ne peut pas être 'mock'")
        if not self.REFRESH_COOKIE_SECURE:
            errors.append("REFRESH_COOKIE_SECURE doit être à true")
        if not self.cors_origins_list:
            errors.append("CORS_ORIGINS doit lister l'adresse du dashboard Web")

        if errors:
            raise ValueError("Configuration de production invalide : " + " ; ".join(errors))
        return self

    # ------------------------------------------------------------------
    # Valeurs dérivées
    # ------------------------------------------------------------------

    @property
    def cors_origins_list(self) -> list[str]:
        return [o.strip() for o in self.CORS_ORIGINS.split(",") if o.strip()]

    @property
    def google_client_ids_list(self) -> list[str]:
        return [c.strip() for c in self.GOOGLE_CLIENT_IDS.split(",") if c.strip()]

    @property
    def refresh_cookie_path(self) -> str:
        """Le cookie ne part que vers les routes d'authentification."""
        return f"{self.API_V1_PREFIX}/auth"

    @property
    def is_production(self) -> bool:
        return self.APP_ENV == "production"


@lru_cache
def get_settings() -> Settings:
    """Instance unique, mise en cache (lecture du .env une seule fois)."""
    return Settings()


settings = get_settings()