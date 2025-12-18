CREATE DATABASE videojuegos_db;
USE videojuegos_db;

-- DIMENSIONES
CREATE TABLE genero (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE plataforma (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL,
  fabricante VARCHAR(100) NOT NULL,
  UNIQUE KEY uk_plataforma_nombre_fabricante (nombre, fabricante)
);

CREATE TABLE editor (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(150) NOT NULL,
  pais VARCHAR(100),
  UNIQUE KEY uk_editor_nombre (nombre)
);

CREATE TABLE desarrollador (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(150) NOT NULL,
  pais VARCHAR(100),
  UNIQUE KEY uk_desarrollador_nombre (nombre)
);

-- PRODUCTO
CREATE TABLE juego (
  id INT AUTO_INCREMENT PRIMARY KEY,
  titulo VARCHAR(200) NOT NULL,
  precio_base DECIMAL(10,2) NOT NULL CHECK (precio_base >= 0),
  fecha_lanzamiento DATE,
  clasificacion_esrb ENUM('E','E10+','T','M','AO','RP') DEFAULT 'RP',
  genero_id INT,
  editor_id INT,
  CONSTRAINT fk_juego_genero FOREIGN KEY (genero_id) REFERENCES genero(id),
  CONSTRAINT fk_juego_editor FOREIGN KEY (editor_id) REFERENCES editor(id)
);

-- N:M
CREATE TABLE juego_plataforma (
  juego_id INT NOT NULL,
  plataforma_id INT NOT NULL,
  PRIMARY KEY (juego_id, plataforma_id),
  CONSTRAINT fk_jp_juego FOREIGN KEY (juego_id) REFERENCES juego(id) ON DELETE CASCADE,
  CONSTRAINT fk_jp_plataforma FOREIGN KEY (plataforma_id) REFERENCES plataforma(id) ON DELETE CASCADE
);

CREATE TABLE juego_desarrollador (
  juego_id INT NOT NULL,
  desarrollador_id INT NOT NULL,
  rol VARCHAR(100),
  PRIMARY KEY (juego_id, desarrollador_id),
  CONSTRAINT fk_jd_juego FOREIGN KEY (juego_id) REFERENCES juego(id) ON DELETE CASCADE,
  CONSTRAINT fk_jd_desarrollador FOREIGN KEY (desarrollador_id) REFERENCES desarrollador(id) ON DELETE CASCADE
);

-- CLIENTES Y PEDIDOS
CREATE TABLE cliente (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL,
  apellido VARCHAR(100) NOT NULL,
  correo VARCHAR(150) NOT NULL UNIQUE,
  telefono VARCHAR(40),
  creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE pedido (
  id INT AUTO_INCREMENT PRIMARY KEY,
  cliente_id INT NOT NULL,
  fecha_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  estado ENUM('PENDIENTE','PAGADO','ENVIADO','CANCELADO') DEFAULT 'PENDIENTE',
  CONSTRAINT fk_pedido_cliente FOREIGN KEY (cliente_id) REFERENCES cliente(id)
);

CREATE TABLE pedido_linea (
  id INT AUTO_INCREMENT PRIMARY KEY,
  pedido_id INT NOT NULL,
  juego_id INT NOT NULL,
  precio_unitario DECIMAL(10,2) NOT NULL CHECK (precio_unitario >= 0),
  cantidad INT NOT NULL CHECK (cantidad > 0),
  CONSTRAINT fk_pl_pedido FOREIGN KEY (pedido_id) REFERENCES pedido(id) ON DELETE CASCADE,
  CONSTRAINT fk_pl_juego FOREIGN KEY (juego_id) REFERENCES juego(id)
);




INSERT INTO genero (nombre) VALUES ('Acción'), ('Rol'), ('Deportes');

INSERT INTO plataforma (nombre, fabricante) VALUES
  ('PC', 'Varios'),
  ('PlayStation 5', 'Sony'),
  ('Xbox Series X', 'Microsoft');

INSERT INTO editor (nombre, pais) VALUES
  ('Ubisoft', 'Francia'),
  ('Nintendo', 'Japón');

INSERT INTO desarrollador (nombre, pais) VALUES
  ('FromSoftware', 'Japón'),
  ('EA Sports', 'EE.UU.');

-- Juegos
INSERT INTO juego (titulo, precio_base, fecha_lanzamiento, clasificacion_esrb, genero_id, editor_id)
VALUES
  ('Elden Ring', 59.99, '2022-02-25', 'M',
    (SELECT id FROM genero WHERE nombre='Acción'),
    (SELECT id FROM editor WHERE nombre='Ubisoft')),
  ('FIFA 25', 69.99, '2025-09-10', 'E',
    (SELECT id FROM genero WHERE nombre='Deportes'),
    (SELECT id FROM editor WHERE nombre='Nintendo')),
  ('JRPG Quest', 49.99, '2024-06-01', 'T',
    (SELECT id FROM genero WHERE nombre='Rol'),
    (SELECT id FROM editor WHERE nombre='Ubisoft'));

-- N:M plataformas
INSERT INTO juego_plataforma(juego_id, plataforma_id)
SELECT j.id, p.id FROM juego j JOIN plataforma p ON p.nombre IN ('PC','PlayStation 5') WHERE j.titulo='Elden Ring';

INSERT INTO juego_plataforma(juego_id, plataforma_id)
SELECT j.id, p.id FROM juego j JOIN plataforma p ON p.nombre IN ('PlayStation 5','Xbox Series X') WHERE j.titulo='FIFA 25';

INSERT INTO juego_plataforma(juego_id, plataforma_id)
SELECT j.id, p.id FROM juego j JOIN plataforma p ON p.nombre='PC' WHERE j.titulo='JRPG Quest';

-- N:M desarrolladores
INSERT INTO juego_desarrollador(juego_id, desarrollador_id, rol)
SELECT j.id, d.id, 'Principal' FROM juego j JOIN desarrollador d ON d.nombre='FromSoftware' WHERE j.titulo='Elden Ring';

INSERT INTO juego_desarrollador(juego_id, desarrollador_id, rol)
SELECT j.id, d.id, 'Principal' FROM juego j JOIN desarrollador d ON d.nombre='EA Sports' WHERE j.titulo='FIFA 25';

-- Cliente y pedido
INSERT INTO cliente(nombre, apellido, correo, telefono)
VALUES('Kurtley','Howard','kurtley@example.com','+50760000000');

INSERT INTO pedido(cliente_id, estado)
SELECT id, 'PAGADO' FROM cliente WHERE correo='kurtley@example.com';


