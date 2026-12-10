"""Routes de l'utilisateur connecté (/api/v1/me) et vue publique (/api/v1/users/{id})."""

import uuid

from fastapi import APIRouter, status

from app.core.deps import CurrentUser, DbSession
from app.modules.users import service
from app.modules.users.schemas import (
    InterestsUpdate,
    MeOut,
    ProfileUpdate,
    PublicUserOut,
    UserUpdate,
)

router = APIRouter(tags=["Utilisateurs"])


@router.get("/me", response_model=MeOut)
async def get_me(user: CurrentUser, db: DbSession) -> MeOut:
    return await service.build_me(db, user)


@router.patch("/me", response_model=MeOut)
async def update_me(data: UserUpdate, user: CurrentUser, db: DbSession) -> MeOut:
    return await service.update_me(db, user, data)


@router.patch("/me/profile", response_model=MeOut)
async def update_profile(data: ProfileUpdate, user: CurrentUser, db: DbSession) -> MeOut:
    return await service.update_profile(db, user, data)


@router.put("/me/interests", response_model=MeOut)
async def set_interests(data: InterestsUpdate, user: CurrentUser, db: DbSession) -> MeOut:
    return await service.set_interests(db, user, data)


@router.delete("/me", status_code=status.HTTP_204_NO_CONTENT)
async def delete_me(user: CurrentUser, db: DbSession) -> None:
    await service.delete_me(db, user)


@router.get("/users/{user_id}", response_model=PublicUserOut)
async def get_public_user(user_id: uuid.UUID, db: DbSession) -> PublicUserOut:
    return await service.get_public_user(db, user_id)