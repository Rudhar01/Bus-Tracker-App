from __future__ import annotations

import asyncio
from datetime import UTC, datetime
from typing import Any

from fastapi import APIRouter, Query, WebSocket, WebSocketDisconnect

from app.core.firebase import get_rtdb_ref, is_firebase_ready
from app.core.logging import get_logger
from app.core.security import verify_firebase_token
from app.services.demo_simulator import mark_demo_simulator_activity

logger = get_logger(__name__)

router = APIRouter(tags=["WebSocket"])


@router.websocket("/ws/live")
async def live_buses_websocket(
    websocket: WebSocket,
    route_id: str | None = Query(default=None, alias="routeId"),
    token: str | None = Query(default=None),
) -> None:
    """Stream live bus telemetry from RTDB /live with heartbeat & optional routeId filter."""
    if token:
        try:
            verify_firebase_token(token)
        except Exception:  # noqa: BLE001
            await websocket.close(code=4401)
            return

    await websocket.accept()
    mark_demo_simulator_activity()
    last_payload: dict[str, Any] = {}

    async def _receive_pings() -> None:
        while True:
            msg = await websocket.receive_text()
            if msg == "ping":
                await websocket.send_json({"type": "pong", "ts": datetime.now(UTC).isoformat()})

    receiver_task = asyncio.create_task(_receive_pings())

    try:
        tick = 0
        while True:
            buses: dict[str, Any] = {}
            if is_firebase_ready():
                raw = get_rtdb_ref("/live").get()
                if isinstance(raw, dict):
                    for bus_id, entry in raw.items():
                        if not isinstance(entry, dict):
                            continue
                        if route_id and entry.get("routeId") != route_id:
                            continue
                        buses[bus_id] = entry

            if buses != last_payload or tick % 5 == 0:
                await websocket.send_json(
                    {
                        "type": "live_snapshot" if buses != last_payload else "heartbeat",
                        "routeId": route_id,
                        "ts": int(datetime.now(UTC).timestamp() * 1000),
                        "buses": buses,
                    }
                )
                last_payload = buses

            tick += 1
            await asyncio.sleep(2.0)
    except WebSocketDisconnect:
        logger.info("ws_live_disconnected", route_id=route_id)
    finally:
        receiver_task.cancel()
