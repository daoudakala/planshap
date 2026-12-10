"""
Crée le bucket de stockage s'il n'existe pas et autorise la lecture publique des images.

Fonctionne avec le stockage local (pgsty/minio) et avec Cloudflare R2.
Sur R2, la lecture publique se configure dans le tableau de bord Cloudflare
(domaine public du bucket) : le script le signale sans échouer.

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


if __name__ == "__main__":
    main()