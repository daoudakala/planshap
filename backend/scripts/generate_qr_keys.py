"""
Génère la paire de clés Ed25519 qui signe les QR codes des billets.

- Clé privée : reste UNIQUEMENT sur le serveur (signature des billets).
- Clé publique : peut être distribuée aux apps de contrôle pour vérifier
  les billets hors-ligne (mode secours, cahier des charges §21).

Usage (depuis backend/) : python scripts/generate_qr_keys.py
Copier les deux lignes affichées dans .env (et dans les variables Render).
⚠ Changer les clés invalide tous les billets déjà émis.
"""

import base64

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey


def main() -> None:
    private_key = Ed25519PrivateKey.generate()

    private_raw = private_key.private_bytes(
        encoding=serialization.Encoding.Raw,
        format=serialization.PrivateFormat.Raw,
        encryption_algorithm=serialization.NoEncryption(),
    )
    public_raw = private_key.public_key().public_bytes(
        encoding=serialization.Encoding.Raw,
        format=serialization.PublicFormat.Raw,
    )

    print("# À copier dans .env — ne jamais commiter la clé privée")
    print(f"QR_SIGNING_PRIVATE_KEY={base64.b64encode(private_raw).decode()}")
    print(f"QR_SIGNING_PUBLIC_KEY={base64.b64encode(public_raw).decode()}")


if __name__ == "__main__":
    main()