from fastapi import FastAPI, Depends, HTTPException, status
from sqlalchemy.orm import Session
from fastapi.security import OAuth2PasswordRequestForm
from typing import List
import datetime

# --- IMPORTANTE: Importar CORS para que funcione en Chrome ---
from fastapi.middleware.cors import CORSMiddleware 

# Importamos nuestros archivos locales
import models
import schemas
import auth
import database

# Creamos las tablas
database.Base.metadata.create_all(bind=database.engine)

app = FastAPI(title="API Paquexpress", version="1.0.0")

# --- CONFIGURACIÓN CORS (Permitir Chrome y Flutter Web) ---
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"], # Acepta peticiones de cualquier origen (Chrome, Celular, Postman)
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
# ----------------------------------------------------------

# --- ENDPOINT 1: LOGIN (Generar Token) ---
@app.post("/token", response_model=schemas.Token)
def login_for_access_token(form_data: OAuth2PasswordRequestForm = Depends(), db: Session = Depends(database.get_db)):
    user = db.query(models.User).filter(models.User.username == form_data.username).first()
    if not user or not auth.verify_password(form_data.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Usuario o contraseña incorrectos",
            headers={"WWW-Authenticate": "Bearer"},
        )
    access_token = auth.create_access_token(data={"sub": user.username})
    return {"access_token": access_token, "token_type": "bearer"}

# --- ENDPOINT DE AYUDA: CREAR USUARIO Y PAQUETES ---
@app.post("/setup-datos")
def crear_datos_prueba(db: Session = Depends(database.get_db)):
    if db.query(models.User).first():
        return {"mensaje": "Datos ya existen"}
    
    # 1. Crear Agente
    password_encriptada = auth.get_password_hash("1234")
    agente = models.User(username="agente1", password_hash=password_encriptada, nombre_completo="Juan Perez")
    db.add(agente)
    db.commit()
    db.refresh(agente)

    # 2. Asignar Paquetes
    p1 = models.Package(
        descripcion="Caja Frágil", direccion_destino="Av. Los Arcos 123", 
        latitud_destino=20.5930, longitud_destino=-100.3730, agente_id=agente.id
    )
    p2 = models.Package(
        descripcion="Sobre Documentos", direccion_destino="Centro Histórico", 
        latitud_destino=20.5940, longitud_destino=-100.3920, agente_id=agente.id
    )
    db.add_all([p1, p2])
    db.commit()
    return {"mensaje": "Usuario 'agente1' (pass: 1234) y paquetes creados."}

# --- ENDPOINT 2: OBTENER MIS PAQUETES ASIGNADOS ---
@app.get("/mis-paquetes", response_model=List[schemas.PackageDisplay])
def obtener_paquetes(current_user: models.User = Depends(auth.get_current_user), db: Session = Depends(database.get_db)):
    paquetes = db.query(models.Package).filter(
        models.Package.agente_id == current_user.id,
        models.Package.estado == "pendiente"
    ).all()
    return paquetes

# --- ENDPOINT 3: REGISTRAR ENTREGA (FOTO + GPS) ---
@app.post("/paquetes/{paquete_id}/entregar")
def entregar_paquete(
    paquete_id: int, 
    entrega: schemas.EntregaUpdate, 
    current_user: models.User = Depends(auth.get_current_user),
    db: Session = Depends(database.get_db)
):
    paquete = db.query(models.Package).filter(models.Package.id == paquete_id).first()
    
    if not paquete:
        raise HTTPException(status_code=404, detail="Paquete no encontrado")
    
    if paquete.agente_id != current_user.id:
        raise HTTPException(status_code=403, detail="No tienes permiso sobre este paquete")

    # Actualizar datos
    paquete.estado = "entregado"
    paquete.foto_evidencia = entrega.foto_base64
    paquete.latitud_entrega = entrega.latitud_actual
    paquete.longitud_entrega = entrega.longitud_actual
    paquete.fecha_entrega = datetime.datetime.now()
    
    db.commit()
    return {"mensaje": "Entrega registrada exitosamente"}