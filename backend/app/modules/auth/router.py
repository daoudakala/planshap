"""Routes d'authentification : /api/v1/auth/..."""

from fastapi import APIRouter, Depends, status

from app.core.config import settings
from app.core.deps import Client, CurrentUser, DbSession
from app.core.rate_limit import rate_limit
from app.modules.auth import service
from app.modules.auth.schemas import (
    ChangePasswordRequest,
    GoogleLoginRequest,
    LoginRequest,
    RefreshRequest,
    RegisterRequest,
    TokenPair,
)

router = APIRouter(prefix="/auth", tags=["Auth"])

_login_limit = Depends(rate_limit("auth", settings.RATE_LIMIT_LOGIN))


@router.post(
    "/register",
    response_model=TokenPair,
    status_code=status.HTTP_201_CREATED,
    dependencies=[_login_limit],
)
async def register(data: RegisterRequest, db: DbSession, client: Client) -> TokenPair:
    return await service.register(db, data, client)


@router.post("/login", response_model=TokenPair, dependencies=[_login_limit])
async def login(data: LoginRequest, db: DbSession, client: Client) -> TokenPair:
    return await service.login(db, data, client)


@router.post("/google", response_model=TokenPair, dependencies=[_login_limit])
async def login_with_google(data: GoogleLoginRequest, db: DbSession, client: Client) -> TokenPair:
    return await service.login_with_google(db, data, client)


@router.post("/refresh", response_model=TokenPair)
async def refresh(data: RefreshRequest, db: DbSession, client: Client) -> TokenPair:
    return await service.refresh_tokens(db, data.refresh_token, client)


@router.post("/logout", status_code=status.HTTP_204_NO_CONTENT)
async def logout(data: RefreshRequest, db: DbSession) -> None:
    await service.logout(db, data.refresh_token)


@router.post("/logout-all", status_code=status.HTTP_204_NO_CONTENT)
async def logout_all(user: CurrentUser, db: DbSession) -> None:
    await service.logout_all(db, user)


@router.post(
    "/change-password",
    status_code=status.HTTP_204_NO_CONTENT,
    dependencies=[_login_limit],
)
async def change_password(data: ChangePasswordRequest, user: CurrentUser, db: DbSession) -> None:
    await service.change_password(db, user, data.current_password, data.new_password)