"""
NeuraAI Security Headers Middleware
Phase 20: Adds essential OWASP and HIPAA-aligned security headers to all responses.
"""
from starlette.middleware.base import BaseHTTPMiddleware
from starlette.requests import Request
from starlette.responses import Response


class SecurityHeadersMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, request: Request, call_next) -> Response:
        response: Response = await call_next(request)
        
        # Prevent clickjacking
        response.headers["X-Frame-Options"] = "DENY"
        # Prevent MIME type sniffing
        response.headers["X-Content-Type-Options"] = "nosniff"
        # Strict Referrer policy
        response.headers["Referrer-Policy"] = "strict-origin-when-cross-origin"
        # Cross-site scripting filter
        response.headers["X-XSS-Protection"] = "1; mode=block"
        # Strict Transport Security (HSTS)
        response.headers["Strict-Transport-Security"] = "max-age=31536000; includeSubDomains"
        # Restrict permissions for sensitive capabilities
        response.headers["Permissions-Policy"] = "geolocation=(), microphone=()"
        
        return response