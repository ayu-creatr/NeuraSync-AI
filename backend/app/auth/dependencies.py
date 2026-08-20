"""
NeuraAI Auth Dependencies & Server-Side Role Guard Middleware
Enforces JWT authentication and server-side role validation per agent_rules,md.
"""
from typing import List, Callable
from fastapi import Depends, Header, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from app.core.security import decode_token
from app.auth.models import UserRole
from app.core.exceptions import UnauthorizedException, ForbiddenException

security_scheme = HTTPBearer(auto_error=False)


async def get_current_token_payload(
    credentials: HTTPAuthorizationCredentials = Depends(security_scheme)
) -> dict:
    """Extracts and verifies JWT token from Authorization header."""
    if not credentials or not credentials.credentials:
        raise UnauthorizedException(message="Authentication token missing.")
    payload = decode_token(credentials.credentials)
    if payload.get("type") != "access":
        raise UnauthorizedException(message="Invalid token type.")
    return payload


def role_guard(allowed_roles: List[UserRole]) -> Callable:
    """
    Server-side Role Guard Middleware dependency.
    Rejects request if user role is not contained within allowed_roles.
    """
    async def _role_checker(payload: dict = Depends(get_current_token_payload)) -> dict:
        user_role = payload.get("role")
        allowed_values = [r.value for r in allowed_roles]
        if user_role not in allowed_values:
            raise ForbiddenException(
                message=f"Access denied. User role '{user_role}' is not authorized for this resource."
            )
        return payload

    return _role_checker
