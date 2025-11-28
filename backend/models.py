from sqlalchemy import Column, Integer, String, Float, DateTime, ForeignKey, Text
from sqlalchemy.orm import relationship
from database import Base
import datetime

# --- CLASE USUARIO (AGENTE) ---
class User(Base):
    __tablename__ = "agentes"

    id = Column(Integer, primary_key=True, index=True)
    username = Column(String(50), unique=True, index=True)
    password_hash = Column(String(255))
    nombre_completo = Column(String(100))

    # Relación con paquetes
    paquetes = relationship("Package", back_populates="agente")

# --- CLASE PAQUETE ---
class Package(Base):
    __tablename__ = "paquetes"

    id = Column(Integer, primary_key=True, index=True)
    descripcion = Column(String(200))
    direccion_destino = Column(String(200))
    latitud_destino = Column(Float)
    longitud_destino = Column(Float)
    
    # Estado: 'pendiente' o 'entregado'
    estado = Column(String(20), default="pendiente")
    
    # Evidencias
    foto_evidencia = Column(Text, nullable=True) 
    latitud_entrega = Column(Float, nullable=True)
    longitud_entrega = Column(Float, nullable=True)
    fecha_entrega = Column(DateTime, nullable=True)

    agente_id = Column(Integer, ForeignKey("agentes.id"))
    agente = relationship("User", back_populates="paquetes")