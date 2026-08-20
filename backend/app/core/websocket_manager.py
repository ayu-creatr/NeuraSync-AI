"""
NeuraAI Core WebSocket Connection Manager
Handles real-time WebSocket sessions, status, and messaging.
"""
from typing import Dict
from fastapi import WebSocket


class ConnectionManager:
    def __init__(self):
        # Maps client_id (String) to active WebSocket connection
        self.active_connections: Dict[str, WebSocket] = {}

    async def connect(self, websocket: WebSocket, client_id: str):
        await websocket.accept()
        self.active_connections[client_id] = websocket

    def disconnect(self, client_id: str):
        if client_id in self.active_connections:
            del self.active_connections[client_id]

    async def send_personal_message(self, message: dict, client_id: str):
        websocket = self.active_connections.get(client_id)
        if websocket:
            await websocket.send_json(message)

    async def broadcast(self, message: dict):
        for connection in list(self.active_connections.values()):
            try:
                await connection.send_json(message)
            except Exception:
                # Connection might be dead, handled during disconnection
                pass


manager = ConnectionManager()
