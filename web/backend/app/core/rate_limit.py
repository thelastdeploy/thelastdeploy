# web/backend/app/core/rate_limit.py

import time
from collections import defaultdict, deque
from threading import Lock

from fastapi import HTTPException, Request, status

_buckets: dict[str, deque[float]] = defaultdict(deque)
_lock = Lock()


def rate_limit(scope: str, max_requests: int, window_seconds: int = 60):
    """Return a FastAPI dependency that enforces an in-memory sliding-window rate limit per client IP."""

    async def _dependency(request: Request) -> None:
        forwarded = request.headers.get("x-forwarded-for", "")
        client_ip = forwarded.split(",")[0].strip() if forwarded else (request.client.host if request.client else "unknown")
        key = f"{scope}:{client_ip}"
        now = time.monotonic()
        cutoff = now - window_seconds

        with _lock:
            q = _buckets[key]
            while q and q[0] < cutoff:
                q.popleft()
            if len(q) >= max_requests:
                raise HTTPException(
                    status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                    detail="Too many requests. Please try again shortly.",
                )
            q.append(now)

    return _dependency

