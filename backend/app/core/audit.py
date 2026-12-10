"""
Journalisation automatique des actions sensibles (§37).

Usage (api/v1.py) : dépendance posée sur un routeur entier
    APIRouter(prefix="/admin", dependencies=[Depends(audit_trail)])

Journalisé :
- toute écriture (POST, PUT, PATCH, DELETE) ;
- les lectures de routes contenant « /finance/ » (données financières sensibles).

Le contenu envoyé est nettoyé (mots de passe, jetons, numéros de compte masqués)
et tronqué. L'écriture se fait dans une session dédiée : le journal est conservé
même si l'action échoue ou est annulée.
"""

import json
import logging
import uuid
from collections.abc import AsyncGenerator
from typing import Any

from fastapi import Request

from app.core.config import settings
from app.core.database import async_session_factory
from app.core.deps import CurrentUser, get_client_ip
from app.core.exceptions import AppError

logger = logging.getLogger("planshap.audit")

SENSITIVE_KEYS = {
    "password", "current_password", "new_password", "token", "refresh_token",
    "id_token", "account_number", "qr_token", "secret",
}
MAX_PAYLOAD_CHARS = 4000
WRITE_METHODS = {"POST", "PUT", "PATCH", "DELETE"}


def _sanitize(value: Any) -> Any:
    if isinstance(value, dict):
        return {
            k: "***" if k.lower() in SENSITIVE_KEYS
            else _mask_phone(v) if k.lower() in ("phone", "whatsapp") and isinstance(v, str)
            else _sanitize(v)
            for k, v in value.items()
        }
    if isinstance(value, list):
        return [_sanitize(v) for v in value[:50]]
    return value


def _mask_phone(phone: str) -> str:
    return phone[:6] + "•••" + phone[-2:] if len(phone) > 8 else "•••"


async def _payload(request: Request) -> dict | None:
    if request.method not in WRITE_METHODS:
        return None
    body = await request.body()
    if not body:
        return None
    if "application/json" not in request.headers.get("content-type", ""):
        return {"_raw": f"<{len(body)} octets non JSON>"}
    try:
        data = _sanitize(json.loads(body))
    except ValueError:
        return {"_raw": "<JSON illisible>"}
    text = json.dumps(data, ensure_ascii=False)
    return data if len(text) <= MAX_PAYLOAD_CHARS else {"_truncated": text[:MAX_PAYLOAD_CHARS]}


def _should_log(request: Request) -> bool:
    return request.method in WRITE_METHODS or "/finance/" in request.url.path


def _template(request: Request) -> str:
    """
    Chemin complet de la route, paramètres remplacés par leur nom :
    « /business/organizers/{organizer_id} ».

    Reconstruit depuis l'URL : la route résolue (scope["route"]) ne porte pas toujours les préfixes
    des routeurs parents (« /organizers/{organizer_id} »), ce qui confondait /admin et /business.
    """
    path = request.url.path.removeprefix(settings.API_V1_PREFIX)
    parts = path.split("/")
    names = {str(value): name for name, value in request.path_params.items()}
    return "/".join(f"{{{names[part]}}}" if part in names else part for part in parts)


def _describe(request: Request) -> tuple[str, str, uuid.UUID | None]:
    """(action, ressource, identifiant ciblé) à partir de l'URL et des paramètres de la route."""
    template = _template(request)
    segments = [s for s in template.split("/") if s and not s.startswith("{")]
    resource = next((s for s in segments if s not in ("admin", "business")), "unknown")

    target_id = None
    for value in request.path_params.values():
        try:
            target_id = uuid.UUID(str(value))
            break
        except ValueError:
            continue
    return f"{request.method} {template}", resource[:50], target_id


async def audit_trail(request: Request, user: CurrentUser) -> AsyncGenerator[None, None]:
    if not _should_log(request):
        yield
        return

    payload = await _payload(request)
    outcome, error_code = "success", None
    try:
        yield
    except AppError as exc:
        outcome, error_code = "failure", exc.code
        raise
    except Exception:
        outcome, error_code = "failure", "internal_error"
        raise
    finally:
        await _write(request, user, payload, outcome, error_code)


async def _write(request: Request, user, payload, outcome: str, error_code: str | None) -> None:  # noqa: ANN001
    from app.modules.audit.models import AuditLog   # import tardif : évite une boucle au démarrage

    action, resource, target_id = _describe(request)
    try:
        async with async_session_factory() as db:
            db.add(
                AuditLog(
                    actor_id=user.id,
                    actor_name=user.full_name,
                    actor_roles=user.role_values,
                    action=action[:200],
                    resource=resource,
                    target_id=target_id,
                    path_params={k: str(v) for k, v in request.path_params.items()},
                    payload=payload,
                    outcome=outcome,
                    error_code=error_code,
                    ip_address=get_client_ip(request),
                    user_agent=(request.headers.get("user-agent") or "")[:300] or None,
                )
            )
            await db.commit()
    except Exception:  # noqa: BLE001
        # Le journal ne doit jamais bloquer une action ; l'incident est tracé dans les logs serveur
        logger.exception("Écriture du journal d'audit impossible : %s", action)