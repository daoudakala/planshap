"""
Stockage objet compatible S3 (Cloudflare R2 en production, MinIO en local).

- URL signée PUT : l'app envoie le fichier directement au stockage, sans passer par l'API.
- Vérification après envoi (taille, type réels), suppression.

boto3 étant synchrone, les appels sont exécutés dans un thread.
"""

import asyncio
from dataclasses import dataclass
from functools import lru_cache

import boto3
from botocore.client import Config
from botocore.exceptions import ClientError

from app.core.config import settings
from app.core.exceptions import BadRequestError


@dataclass(frozen=True)
class StoredObject:
    size: int
    content_type: str


@lru_cache
def _client():  # noqa: ANN202
    if not settings.STORAGE_ENDPOINT_URL or not settings.STORAGE_ACCESS_KEY:
        raise BadRequestError("Stockage des fichiers non configuré", code="storage_not_configured")
    return boto3.client(
        "s3",
        endpoint_url=settings.STORAGE_ENDPOINT_URL,
        aws_access_key_id=settings.STORAGE_ACCESS_KEY,
        aws_secret_access_key=settings.STORAGE_SECRET_KEY,
        region_name=settings.STORAGE_REGION,
        config=Config(signature_version="s3v4", s3={"addressing_style": "path"}),
    )


def public_url(key: str) -> str:
    return f"{settings.STORAGE_PUBLIC_BASE_URL.rstrip('/')}/{key}"


def key_from_public_url(url: str) -> str | None:
    """Retrouve la clé d'un fichier à partir de son URL publique (None si ce n'est pas notre stockage)."""
    base = settings.STORAGE_PUBLIC_BASE_URL.rstrip("/") + "/"
    return url[len(base):] if url.startswith(base) else None


def is_own_url(url: str | None) -> bool:
    return bool(url) and key_from_public_url(url) is not None


async def presigned_put_url(key: str, content_type: str) -> str:
    """URL d'envoi valable STORAGE_UPLOAD_URL_EXPIRE_SECONDS, liée au type de fichier annoncé."""
    return await asyncio.to_thread(
        _client().generate_presigned_url,
        "put_object",
        Params={"Bucket": settings.STORAGE_BUCKET, "Key": key, "ContentType": content_type},
        ExpiresIn=settings.STORAGE_UPLOAD_URL_EXPIRE_SECONDS,
        HttpMethod="PUT",
    )


async def head(key: str) -> StoredObject | None:
    try:
        response = await asyncio.to_thread(
            _client().head_object, Bucket=settings.STORAGE_BUCKET, Key=key
        )
    except ClientError as exc:
        if exc.response.get("Error", {}).get("Code") in ("404", "NoSuchKey", "NotFound"):
            return None
        raise
    return StoredObject(size=response["ContentLength"], content_type=response.get("ContentType", ""))


async def delete(key: str) -> None:
    await asyncio.to_thread(_client().delete_object, Bucket=settings.STORAGE_BUCKET, Key=key)