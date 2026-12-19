"""
Routes d'authentification : /api/v1/auth/...

Dashboard Web (en-tête `X-PlanShap-Client: web`) : refresh token en cookie HttpOnly
(voir web_session) ; apps mobiles : refresh token dans le corps.
"""

from fastapi import APIRouter, Depends, Request, Response, status

from app.core.config import settings
from app.core.deps import Client, CurrentUser, DbSession
from app.core.exceptions import BadRequestError
from app.core.rate_limit import rate_limit
from app.modules.auth import service, web_session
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
async def register(
    data: RegisterRequest, request: Request, response: Response, db: DbSession, client: Client
) -> TokenPair:
    web = web_session.is_web_request(request)
    return web_session.deliver(response, await service.register(db, data, client), web=web)


@router.post("/login", response_model=TokenPair, dependencies=[_login_limit])
async def login(data: LoginRequest, request: Request, response: Response, db: DbSession, client: Client) -> TokenPair:
    web = web_session.is_web_request(request)
    return web_session.deliver(response, await service.login(db, data, client), web=web)


@router.post("/google", response_model=TokenPair, dependencies=[_login_limit])
async def login_with_google(
    data: GoogleLoginRequest, request: Request, response: Response, db: DbSession, client: Client
) -> TokenPair:
    web = web_session.is_web_request(request)
    return web_session.deliver(response, await service.login_with_google(db, data, client), web=web)


@router.post("/refresh", response_model=TokenPair)
async def refresh(
    request: Request,
    response: Response,
    db: DbSession,
    client: Client,
    data: RefreshRequest | None = None,
) -> TokenPair:
    """Web : jeton lu dans le cookie (corps vide) ; mobile : `refresh_token` dans le corps."""
    if web_session.is_web_request(request):
        token = web_session.require_cookie_token(request)
        return web_session.deliver(response, await service.refresh_tokens(db, token, client), web=True)
    if data is None:
        raise BadRequestError("Jeton de renouvellement manquant", code="refresh_token_required")
    return await service.refresh_tokens(db, data.refresh_token, client)


@router.post("/logout", status_code=status.HTTP_204_NO_CONTENT)
async def logout(request: Request, response: Response, db: DbSession, data: RefreshRequest | None = None) -> None:
    if web_session.is_web_request(request):
        if token := web_session.cookie_token(request):
            await service.logout(db, token)
        web_session.clear_cookie(response)
        return
    if data is None:
        raise BadRequestError("Jeton de renouvellement manquant", code="refresh_token_required")
    await service.logout(db, data.refresh_token)


@router.post("/logout-all", status_code=status.HTTP_204_NO_CONTENT)
async def logout_all(request: Request, response: Response, user: CurrentUser, db: DbSession) -> None:
    web = web_session.is_web_request(request)
    await service.logout_all(db, user)
    if web:
        web_session.clear_cookie(response)


@router.post(
    "/change-password",
    status_code=status.HTTP_204_NO_CONTENT,
    dependencies=[_login_limit],
)
async def change_password(data: ChangePasswordRequest, user: CurrentUser, db: DbSession) -> None:
    await service.change_password(db, user, data.current_password, data.new_password)