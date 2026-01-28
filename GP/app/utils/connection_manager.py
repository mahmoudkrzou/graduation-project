# app/utils/connection_manager.py
from fastapi import WebSocket
from typing import Dict

class ConnectionManager:
    def __init__(self):
        self.active_users: Dict[int, WebSocket] = {}   # logged-in users
        self.active_guests: Dict[str, WebSocket] = {}  # guests

    async def connect_user(self, user_id: int, websocket: WebSocket):
        await websocket.accept()
        self.active_users[user_id] = websocket

    async def connect_guest(self, guest_id: str, websocket: WebSocket):
        await websocket.accept()
        self.active_guests[guest_id] = websocket

    def disconnect_user(self, user_id: int):
        self.active_users.pop(user_id, None)

    def disconnect_guest(self, guest_id: str):
        self.active_guests.pop(guest_id, None)

    async def send_to_user(self, user_id: int, message: dict):
        ws = self.active_users.get(user_id)
        if ws:
            await ws.send_json(message)

    async def broadcast(self, message: dict):
        # Send to users
        for user_id, ws in list(self.active_users.items()):
            try:
                await ws.send_json(message)
            except:
                self.disconnect_user(user_id)
        # Send to guests
        for guest_id, ws in list(self.active_guests.items()):
            try:
                await ws.send_json(message)
            except:
                self.disconnect_guest(guest_id)

manager = ConnectionManager()
