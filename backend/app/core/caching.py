"""
NeuraAI Caching Module
Phase 19: High-performance in-memory cache with TTL expiration and decorators.
"""
import time
import functools
import asyncio
from typing import Any, Dict, Optional, Tuple


class CacheEntry:
    def __init__(self, value: Any, expires_at: float):
        self.value = value
        self.expires_at = expires_at

    def is_expired(self) -> bool:
        return time.time() > self.expires_at


class CacheManager:
    def __init__(self):
        self._store: Dict[str, CacheEntry] = {}

    def get(self, key: str) -> Optional[Any]:
        """Retrieves a cached value if not expired."""
        entry = self._store.get(key)
        if not entry:
            return None
        if entry.is_expired():
            del self._store[key]
            return None
        return entry.value

    def set(self, key: str, value: Any, ttl_seconds: int = 60):
        """Stores a value in cache with TTL."""
        self._store[key] = CacheEntry(value=value, expires_at=time.time() + ttl_seconds)

    def invalidate(self, key: str):
        """Removes a specific cache key."""
        if key in self._store:
            del self._store[key]

    def clear(self):
        """Clears all cached entries."""
        self._store.clear()

    def cleanup_expired(self) -> int:
        """Purges all expired entries from memory."""
        now = time.time()
        expired_keys = [k for k, v in self._store.items() if now > v.expires_at]
        for k in expired_keys:
            del self._store[k]
        return len(expired_keys)


global_cache = CacheManager()


def cached(ttl_seconds: int = 60, key_prefix: str = ""):
    """Async function decorator for caching return values."""
    def decorator(func):
        @functools.wraps(func)
        async def wrapper(*args, **kwargs):
            key = f"{key_prefix}:{func.__name__}:{str(args)}:{str(kwargs)}"
            cached_val = global_cache.get(key)
            if cached_val is not None:
                return cached_val
            result = await func(*args, **kwargs)
            global_cache.set(key, result, ttl_seconds=ttl_seconds)
            return result
        return wrapper
    return decorator