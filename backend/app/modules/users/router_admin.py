"""
Administration des comptes : /api/v1/admin/users/...  (cahier des charges §32 « Gestion utilisateurs »)

  GET   /admin/users                  liste (?q=nom|téléphone|e-mail, ?role=, ?status_filter=)
  GET   /admin/users/{user_id}
  PUT   /admin/users/{user_id}/status  suspendre / réactiver (déconnexion immédiate si suspendu)
  PUT   /admin/users/{user_id}/roles   rôles (admin / super_admin : super-administrateur uniquement)
"""

import uuid

from fastapi import APIRouter

from app.core.deps import AdminUser, DbSession
from app.core.enums import UserRole, UserStatus
from app.core.pagination import Page, Pagination
from app.modules.users import service
from app.modules.users.schemas import UserAdminOut, UserRolesUpdate, UserStatusUpdate

router = APIRouter(prefix="/users", tags=["Admin · Utilisateurs"])


@router.get("", response_model=Page[UserAdminOut])
async def list_users(
    _: AdminUser,
    db: DbSession,
    pagination: Pagination,
    q: str | None = None,
    role: UserRole | None = None,
    status_filter: UserStatus | None = None,
) -> Page[UserAdminOut]:
    return await service.admin_list_users(db, pagination, q=q, role=role, status=status_filter)


@router.get("/{user_id}", response_model=UserAdminOut)
async def get_user(user_id: uuid.UUID, _: AdminUser, db: DbSession) -> UserAdminOut:
    return await service.admin_get_user(db, user_id)


@router.put("/{user_id}/status", response_model=UserAdminOut)
async def set_status(
    user_id: uuid.UUID, data: UserStatusUpdate, admin: AdminUser, db: DbSession
) -> UserAdminOut:
    return await service.admin_set_status(db, admin, user_id, data)


@router.put("/{user_id}/roles", response_model=UserAdminOut)
async def set_roles(
    user_id: uuid.UUID, data: UserRolesUpdate, admin: AdminUser, db: DbSession
) -> UserAdminOut:
    return await service.admin_set_roles(db, admin, user_id, data)