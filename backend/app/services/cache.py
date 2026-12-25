from __future__ import annotations

import threading
import time
from collections.abc import Callable
from typing import Any


class TTLCache:
    """Tiny thread-safe cache: a value lives for `ttl` seconds, then reloads."""

    def __init__(self) -> None:
        self._data: dict[str, tuple[float, Any]] = {}
        self._lock = threading.Lock()

    def get_or_load(self, key: str, ttl: float, loader: Callable[[], Any]) -> Any:
        now = time.monotonic()
        with self._lock:
            hit = self._data.get(key)
            if hit and now - hit[0] < ttl:
                return hit[1]
        value = loader()  # run the slow Firestore read outside the lock
        with self._lock:
            self._data[key] = (time.monotonic(), value)
        return value

    def invalidate(self, *keys: str) -> None:
        with self._lock:
            if keys:
                for key in keys:
                    self._data.pop(key, None)
            else:
                self._data.clear()


firestore_cache = TTLCache()