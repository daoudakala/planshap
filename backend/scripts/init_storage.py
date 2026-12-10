"""
Crée le bucket de stockage s'il n'existe pas, autorise la lecture publique des images
et l'envoi direct depuis les navigateurs autorisés (CORS).

Fonctionne avec le stockage local (pgsty/minio) et avec Cloudflare R2.
Sur R2, la lecture publique se configure dans le tableau de bord Cloudflare
(domaine public du bucket) : le script le signale sans échouer.

CORS : le dashboard Web envoie les images par PUT sur l'URL présignée, depuis son origine
(ex. http://localhost:5200). Les origines autorisées sont celles de CORS_ORIGINS.
MinIO n'implémente pas toujours PutBucketCors : il autorise alors toutes les origines par défaut
(variable MINIO_API_CORS_ALLOW_ORIGIN) et le script le signale sans échouer.

Usage (depuis backend/) : python scripts/init_storage.py
"""

import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import boto3  # noqa: E402
from botocore.client import Config  # noqa: E402
from botocore.exceptions import ClientError  # noqa: E402

from app.core.config import settings  # noqa: E402


def main() -> None:
    client = boto3.client(
        "s3",
        endpoint_url=settings.STORAGE_ENDPOINT_URL,
        aws_access_key_id=settings.STORAGE_ACCESS_KEY,
        aws_secret_access_key=settings.STORAGE_SECRET_KEY,
        region_name=settings.STORAGE_REGION,
        config=Config(signature_version="s3v4", s3={"addressing_style": "path"}),
    )
    bucket = settings.STORAGE_BUCKET

    # 1. Création du bucket
    try:
        client.head_bucket(Bucket=bucket)
        print(f"Bucket '{bucket}' déjà présent")
    except ClientError:
        client.create_bucket(Bucket=bucket)
        print(f"Bucket '{bucket}' créé")

    # 2. Lecture publique des objets (images des lieux, affiches…)
    policy = {
        "Version": "2012-10-17",
        "Statement": [
            {
                "Effect": "Allow",
                "Principal": {"AWS": ["*"]},
                "Action": ["s3:GetObject"],
                "Resource": [f"arn:aws:s3:::{bucket}/*"],
            }
        ],
    }
    try:
        client.put_bucket_policy(Bucket=bucket, Policy=json.dumps(policy))
        print("Lecture publique activée")
    except ClientError as exc:
        print(
            "Politique publique non appliquée "
            f"({exc.response['Error'].get('Code')}). "
            "Sur Cloudflare R2, activez l'accès public depuis le tableau de bord."
        )

    # 3. CORS : envoi direct (PUT) depuis le dashboard Web et lecture des images
    origins = settings.cors_origins_list
    if not origins:
        print("CORS non configuré : CORS_ORIGINS est vide")
        return
    cors = {
        "CORSRules": [
            {
                "AllowedOrigins": origins,
                "AllowedMethods": ["GET", "PUT", "HEAD"],
                "AllowedHeaders": ["*"],  # en-têtes du ticket (Content-Type…)
                "MaxAgeSeconds": 3600,
            }
        ]
    }
    try:
        client.put_bucket_cors(Bucket=bucket, CORSConfiguration=cors)
        print("CORS appliqué pour : " + ", ".join(origins))
    except ClientError as exc:
        print(
            f"CORS non appliqué par le stockage ({exc.response['Error'].get('Code')}). "
            "MinIO : toutes les origines sont autorisées par défaut (MINIO_API_CORS_ALLOW_ORIGIN). "
            "Cloudflare R2 : appliquer r2-cors.json depuis le tableau de bord ou wrangler."
        )


if __name__ == "__main__":
    main()