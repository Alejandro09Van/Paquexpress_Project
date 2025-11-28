CREATE DATABASE IF NOT EXISTS paquexpress;
USE paquexpress;

-- Tabla de Usuarios (Agentes)
CREATE TABLE IF NOT EXISTS agentes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    nombre_completo VARCHAR(100)
);

-- Tabla de Paquetes
CREATE TABLE IF NOT EXISTS paquetes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    descripcion VARCHAR(200),
    direccion_destino VARCHAR(200),
    latitud_destino FLOAT,
    longitud_destino FLOAT,
    estado VARCHAR(20) DEFAULT 'pendiente',
    foto_evidencia LONGTEXT,
    latitud_entrega FLOAT,
    longitud_entrega FLOAT,
    fecha_entrega DATETIME,
    agente_id INT,
    FOREIGN KEY (agente_id) REFERENCES agentes(id)
);

-- Insertar un usuario de prueba (agente1 / 1234)
-- Nota: La contraseña real debe ser hasheada con Bcrypt, esto es solo demostrativo
INSERT INTO agentes (username, password_hash, nombre_completo) VALUES ('agente1', '$2b$12$EixZaYVK1fsbw1ZfbX3OXePaWxwKc.6IymCs7CN52au9gm.fo8ioG', 'Agente Prueba');
