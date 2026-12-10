"""
Crée la règle de commission GLOBALE si aucune n'est active.

Cahier des charges §24 : hypothèse commerciale de 3 % à 5 % par transaction,
à valider après étude des frais du prestataire. Valeur par défaut : 5 %.

Usage (depuis backend/) :
    env/bin/python scripts/seed_commission.py          → 5 %
    env/bin/python scripts/seed_commission.py 3.5      → 3,5 %

Idempotent : si une règle globale active existe, rien n'est créé
(une règle n'est jamais modifiée : pour changer de taux, en créer une nouvelle
depuis le back-office et désactiver l'ancienne).
"""

import asyncio
import sys
from decimal import Decimal, InvalidOperation
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from sqlalchemy import select  # noqa: E402

import app.db.registry  # noqa: E402,F401
from app.core.database import async_session_factory, dispose_engine  # noqa: E402
from app.modules.finance.models import CommissionRule  # noqa: E402


def _read_percent() -> Decimal:
    if len(sys.argv) < 2:
        return Decimal("5")
    try:
        value = Decimal(sys.argv[1].replace(",", "."))
    except InvalidOperation:
        sys.exit("Pourcentage invalide (ex. 5 ou 3.5)")
    if not Decimal(0) <= value <= Decimal(50):
        sys.exit("Le pourcentage doit être compris entre 0 et 50")
    return value


async def main() -> None:
    percent = _read_percent()
    async with async_session_factory() as db:
        existing = await db.scalar(
            select(CommissionRule).where(
                CommissionRule.is_active.is_(True),
                CommissionRule.organizer_id.is_(None),
                CommissionRule.event_id.is_(None),
            )
        )
        if existing:
            print(f"Règle globale déjà active : {existing.percent} % (+ {existing.fixed_per_ticket} FCFA/billet)")
        else:
            db.add(
                CommissionRule(
                    percent=percent,
                    fixed_per_ticket=0,
                    label="Règle globale par défaut (hypothèse §24)",
                )
            )
            await db.commit()
            print(f"Règle globale créée : {percent} %")
    await dispose_engine()


if __name__ == "__main__":
    asyncio.run(main())