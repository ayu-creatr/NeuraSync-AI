"""
NeuraAI Realtime WebSocket Router Module
Exposes endpoints for bidirectional WebSocket streaming.
"""
from fastapi import APIRouter, WebSocket, WebSocketDisconnect
from app.core.websocket_manager import manager

realtime_router = APIRouter()


@realtime_router.websocket("/ws/{client_id}")
async def websocket_endpoint(websocket: WebSocket, client_id: str):
    """
    WebSocket endpoint for real-time clients.
    Echos messages back and logs connection state.
    """
    await manager.connect(websocket, client_id)
    try:
        # Send initial confirmation
        await manager.send_personal_message(
            {"event": "connection_established", "client_id": client_id, "status": "connected"},
            client_id
        )
        
        while True:
            # Wait for incoming JSON message
            data = await websocket.receive_json()
            
            # Simple heartbeat / ping-pong
            if data.get("event") == "ping":
                await manager.send_personal_message({"event": "pong"}, client_id)
            else:
                # Echo other messages back
                await manager.send_personal_message(
                    {"event": "echo", "data": data},
                    client_id
                )
    except WebSocketDisconnect:
        manager.disconnect(client_id)
    except Exception:
        manager.disconnect(client_id)
