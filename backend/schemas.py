from pydantic import BaseModel
from typing import Optional, List
from datetime import datetime

# --- Esquemas de Usuario / Token ---
class Token(BaseModel):
    access_token: str
    token_type: str

class UserBase(BaseModel):
    username: str

class UserCreate(UserBase):
    password: str
    nombre_completo: str

class UserDisplay(UserBase):
    id: int
    nombre_completo: str
    class Config:
        from_attributes = True

# --- Esquemas de Paquetes ---
class PackageBase(BaseModel):
    descripcion: str
    direccion_destino: str
    latitud_destino: float
    longitud_destino: float

class PackageDisplay(PackageBase):
    id: int
    estado: str
    class Config:
        from_attributes = True

# Este es el esquema para cuando el agente entrega el paquete
class EntregaUpdate(BaseModel):
    foto_base64: str  # La imagen vendrá como texto largo
    latitud_actual: float
    longitud_actual: float