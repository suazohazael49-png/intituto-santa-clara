-- ============================================================================
--  Base de datos del sitio web · Instituto Santa Clara (La Paz, Honduras)
--  Motor: MySQL 5.7+ / MariaDB 10.3+ (XAMPP)   ·   Codificación: utf8mb4
--  Cómo usarla: phpMyAdmin → Importar → elegir este archivo (crea la base «isc_web»).
--  Es seguro volver a importarlo: no borra nada (CREATE ... IF NOT EXISTS / INSERT IGNORE).
-- ============================================================================

CREATE DATABASE IF NOT EXISTS isc_web CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE isc_web;
SET NAMES utf8mb4;

-- ---------------------------------------------------------------------------
-- 1. USUARIOS DEL PANEL (quienes administran el sitio)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS usuarios (
  id             INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre         VARCHAR(120) NOT NULL,
  correo         VARCHAR(150) NOT NULL,
  clave_hash     VARCHAR(255) NOT NULL COMMENT 'Resultado de password_hash() de PHP; nunca la clave en texto',
  rol            ENUM('administrador','editor','admisiones') NOT NULL DEFAULT 'editor',
  activo         TINYINT(1)   NOT NULL DEFAULT 1,
  ultimo_acceso  DATETIME     NULL,
  creado_en      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_usuarios_correo (correo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- 2. CONFIGURACIÓN DEL SITIO (datos de contacto, redes, horario…)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS configuracion_sitio (
  clave        VARCHAR(60)  NOT NULL,
  valor        TEXT         NOT NULL,
  descripcion  VARCHAR(160) NULL,
  PRIMARY KEY (clave)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- 3. OFERTA ACADÉMICA Y CURSOS
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS carreras (
  id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  slug         VARCHAR(60)  NOT NULL COMMENT 'Se usa en la página: informatica, asistente-bilingue…',
  nombre       VARCHAR(150) NOT NULL,
  nivel        ENUM('basica','bachillerato') NOT NULL,
  descripcion  TEXT         NULL,
  orden        TINYINT UNSIGNED NOT NULL DEFAULT 0,
  activa       TINYINT(1)   NOT NULL DEFAULT 1,
  PRIMARY KEY (id),
  UNIQUE KEY uq_carreras_slug (slug)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS grados (
  id            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  carrera_id    INT UNSIGNED NOT NULL,
  nombre        VARCHAR(40)  NOT NULL COMMENT 'Séptimo grado, Décimo, Undécimo…',
  seccion       VARCHAR(5)   NOT NULL DEFAULT '' COMMENT 'A, B, C (vacío si no hay secciones)',
  anio_lectivo  SMALLINT UNSIGNED NOT NULL,
  foto          VARCHAR(160) NULL COMMENT 'Archivo de la foto del curso',
  PRIMARY KEY (id),
  UNIQUE KEY uq_grado (carrera_id, nombre, seccion, anio_lectivo),
  CONSTRAINT fk_grados_carrera FOREIGN KEY (carrera_id) REFERENCES carreras (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- 4. PREMATRÍCULA EN LÍNEA (campos del formulario del sitio)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS solicitudes_prematricula (
  id                 INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre_estudiante  VARCHAR(150) NOT NULL,
  nombre_encargado   VARCHAR(150) NOT NULL,
  telefono           VARCHAR(30)  NOT NULL,
  partida_nacimiento  VARCHAR(60)  NOT NULL,
  carrera_id         INT UNSIGNED NULL COMMENT 'NULL = «Otra opción / Consulta»',
  mensaje            TEXT         NULL,
  estado             ENUM('nueva','en_proceso','contactada','inscrita','descartada') NOT NULL DEFAULT 'nueva',
  atendido_por       INT UNSIGNED NULL,
  nota_interna       TEXT         NULL,
  creado_en          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_prematricula_estado (estado, creado_en),
  CONSTRAINT fk_prematricula_carrera FOREIGN KEY (carrera_id)   REFERENCES carreras (id)  ON DELETE SET NULL,
  CONSTRAINT fk_prematricula_usuario FOREIGN KEY (atendido_por) REFERENCES usuarios (id)  ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- 5. MENSAJES DE CONTACTO
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mensajes_contacto (
  id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre     VARCHAR(150) NOT NULL,
  correo     VARCHAR(150) NOT NULL,
  telefono   VARCHAR(30)  NULL,
  asunto     VARCHAR(150) NOT NULL,
  mensaje    TEXT         NOT NULL,
  leido      TINYINT(1)   NOT NULL DEFAULT 0,
  creado_en  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_mensajes_leido (leido, creado_en)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- 6. NOTICIAS
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS noticias (
  id                 INT UNSIGNED NOT NULL AUTO_INCREMENT,
  titulo             VARCHAR(180) NOT NULL,
  slug               VARCHAR(200) NOT NULL,
  resumen            VARCHAR(300) NULL,
  contenido          MEDIUMTEXT   NOT NULL,
  imagen             VARCHAR(160) NULL,
  publicada          TINYINT(1)   NOT NULL DEFAULT 0,
  fecha_publicacion  DATE         NULL,
  autor_id           INT UNSIGNED NULL,
  creado_en          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_noticias_slug (slug),
  KEY idx_noticias_publicada (publicada, fecha_publicacion),
  CONSTRAINT fk_noticias_autor FOREIGN KEY (autor_id) REFERENCES usuarios (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- 7. ACADEMIA ISC DE DEPORTES
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS deportes (
  id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  slug         VARCHAR(40)  NOT NULL,
  nombre       VARCHAR(60)  NOT NULL,
  descripcion  TEXT         NULL,
  orden        TINYINT UNSIGNED NOT NULL DEFAULT 0,
  activo       TINYINT(1)   NOT NULL DEFAULT 1,
  PRIMARY KEY (id),
  UNIQUE KEY uq_deportes_slug (slug)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS fotos_deporte (
  id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  deporte_id   INT UNSIGNED NOT NULL,
  archivo      VARCHAR(160) NOT NULL,
  descripcion  VARCHAR(200) NULL,
  es_portada   TINYINT(1)   NOT NULL DEFAULT 0 COMMENT '1 = foto grande de la sección',
  orden        SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  activa       TINYINT(1)   NOT NULL DEFAULT 1,
  PRIMARY KEY (id),
  UNIQUE KEY uq_foto_deporte (deporte_id, archivo),
  CONSTRAINT fk_fotos_deporte FOREIGN KEY (deporte_id) REFERENCES deportes (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- 8. HISTORIA (línea del tiempo de «Nuestro Instituto»)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS hitos_historia (
  id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  etiqueta     VARCHAR(30)  NOT NULL COMMENT '1977, EVOLUCIÓN, CRECIMIENTO, ACTUALIDAD',
  titulo       VARCHAR(120) NOT NULL,
  descripcion  TEXT         NOT NULL,
  orden        TINYINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  UNIQUE KEY uq_hito_etiqueta (etiqueta)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- 9. VISTA: prematrículas por atender (para el panel)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW vista_prematriculas_pendientes AS
SELECT s.id, s.nombre_estudiante, s.nombre_encargado, s.telefono, s.partida_nacimiento,
       COALESCE(c.nombre, 'Otra opción / Consulta') AS interes,
       s.estado, s.creado_en
FROM solicitudes_prematricula s
LEFT JOIN carreras c ON c.id = s.carrera_id
WHERE s.estado IN ('nueva', 'en_proceso')
ORDER BY s.creado_en DESC;

-- ============================================================================
--  DATOS INICIALES
-- ============================================================================
INSERT IGNORE INTO configuracion_sitio (clave, valor, descripcion) VALUES
  ('nombre_institucion', 'Instituto Santa Clara', 'Nombre oficial'),
  ('lema', 'Formar para construir un mundo fraterno', 'Lema institucional'),
  ('anio_lectivo', '2026', 'Año lectivo en curso'),
  ('telefono', '+504 2774-1033', 'Teléfono fijo'),
  ('whatsapp', '50499390738', 'WhatsApp (formato wa.me, con código de país)'),
  ('correo', 'fratsantaclara16@gmail.com', 'Correo de contacto'),
  ('direccion', 'Bo. La Merced, media cuadra arriba del Hotel del Ángel, Ciudad de La Paz, Honduras', 'Dirección'),
  ('horario', 'Lunes a viernes de 7:00 a. m. a 1:00 p. m.', 'Horario de atención'),
  ('facebook', 'https://www.facebook.com/clara.de.asis.341829', 'Facebook'),
  ('instagram', 'https://www.instagram.com/santaclarambhn', 'Instagram'),
  ('tiktok', 'https://www.tiktok.com/@isc82797', 'TikTok'),
  ('maps_url', 'https://www.google.com/maps/search/?api=1&query=Instituto%20Santa%20Clara%20Bo.%20La%20Merced%20La%20Paz%20Honduras', 'Enlace de Google Maps (reemplazar por el exacto)');

INSERT IGNORE INTO carreras (slug, nombre, nivel, orden) VALUES
  ('informatica',          'Bachillerato Técnico Profesional en Informática', 'bachillerato', 1),
  ('asistente-bilingue',   'Asistente Ejecutivo Bilingüe',                    'bachillerato', 2),
  ('ciencias-humanidades', 'Bachillerato en Ciencias y Humanidades',          'bachillerato', 3),
  ('educacion-basica',     'Tercer Ciclo de Educación Básica',                'basica',       4);

-- Cursos 2026 (una foto por curso)
INSERT IGNORE INTO grados (carrera_id, nombre, seccion, anio_lectivo, foto)
SELECT id, 'Séptimo grado', 'A', 2026, 'curso-septimo-grado-seccion-a.webp' FROM carreras WHERE slug = 'educacion-basica';
INSERT IGNORE INTO grados (carrera_id, nombre, seccion, anio_lectivo, foto)
SELECT id, 'Séptimo grado', 'B', 2026, 'curso-septimo-grado-seccion-b.webp' FROM carreras WHERE slug = 'educacion-basica';
INSERT IGNORE INTO grados (carrera_id, nombre, seccion, anio_lectivo, foto)
SELECT id, 'Séptimo grado', 'C', 2026, 'curso-septimo-grado-seccion-c.webp' FROM carreras WHERE slug = 'educacion-basica';
INSERT IGNORE INTO grados (carrera_id, nombre, seccion, anio_lectivo, foto)
SELECT id, 'Octavo grado', 'A', 2026, 'curso-octavo-grado-seccion-a.webp' FROM carreras WHERE slug = 'educacion-basica';
INSERT IGNORE INTO grados (carrera_id, nombre, seccion, anio_lectivo, foto)
SELECT id, 'Octavo grado', 'B', 2026, 'curso-octavo-grado-seccion-b.webp' FROM carreras WHERE slug = 'educacion-basica';
INSERT IGNORE INTO grados (carrera_id, nombre, seccion, anio_lectivo, foto)
SELECT id, 'Noveno grado', 'A', 2026, 'curso-noveno-grado-seccion-a.webp' FROM carreras WHERE slug = 'educacion-basica';
INSERT IGNORE INTO grados (carrera_id, nombre, seccion, anio_lectivo, foto)
SELECT id, 'Noveno grado', 'B', 2026, 'curso-noveno-grado-seccion-b.webp' FROM carreras WHERE slug = 'educacion-basica';
INSERT IGNORE INTO grados (carrera_id, nombre, seccion, anio_lectivo, foto)
SELECT id, 'Décimo', '', 2026, 'curso-decimo-informatica.webp' FROM carreras WHERE slug = 'informatica';
INSERT IGNORE INTO grados (carrera_id, nombre, seccion, anio_lectivo, foto)
SELECT id, 'Undécimo', '', 2026, 'curso-undecimo-informatica.webp' FROM carreras WHERE slug = 'informatica';
INSERT IGNORE INTO grados (carrera_id, nombre, seccion, anio_lectivo, foto)
SELECT id, 'Duodécimo', '', 2026, 'curso-duodecimo-informatica.webp' FROM carreras WHERE slug = 'informatica';
INSERT IGNORE INTO grados (carrera_id, nombre, seccion, anio_lectivo, foto)
SELECT id, 'Décimo', '', 2026, 'curso-decimo-asistente-ejecutivo-bilingue.webp' FROM carreras WHERE slug = 'asistente-bilingue';
INSERT IGNORE INTO grados (carrera_id, nombre, seccion, anio_lectivo, foto)
SELECT id, 'Undécimo', '', 2026, 'curso-undecimo-asistente-ejecutivo-bilingue.webp' FROM carreras WHERE slug = 'asistente-bilingue';
INSERT IGNORE INTO grados (carrera_id, nombre, seccion, anio_lectivo, foto)
SELECT id, 'Décimo', '', 2026, 'curso-decimo-ciencias-y-humanidades.webp' FROM carreras WHERE slug = 'ciencias-humanidades';
INSERT IGNORE INTO grados (carrera_id, nombre, seccion, anio_lectivo, foto)
SELECT id, 'Undécimo', '', 2026, 'curso-undecimo-ciencias-y-humanidades.webp' FROM carreras WHERE slug = 'ciencias-humanidades';

INSERT IGNORE INTO deportes (slug, nombre, orden) VALUES
  ('voleibol', 'Voleibol', 1), ('basquetbol', 'Básquetbol', 2), ('futbol-sala', 'Fútbol sala', 3),
  ('tenis-de-mesa', 'Tenis de mesa', 4), ('natacion', 'Natación', 5);

-- Fotos de la Academia (la primera de cada deporte es la portada)
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-portada-voleibol.webp', 1, 0 FROM deportes WHERE slug = 'voleibol';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-voleibol-equipo.webp', 0, 1 FROM deportes WHERE slug = 'voleibol';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-voleibol-partido.webp', 0, 2 FROM deportes WHERE slug = 'voleibol';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-portada-basquetbol.webp', 1, 0 FROM deportes WHERE slug = 'basquetbol';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-basquet-entrenador.webp', 0, 1 FROM deportes WHERE slug = 'basquetbol';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-basquet-cancha.webp', 0, 2 FROM deportes WHERE slug = 'basquetbol';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-portada-futbol-sala.webp', 1, 0 FROM deportes WHERE slug = 'futbol-sala';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-equipo-alineado.webp', 0, 1 FROM deportes WHERE slug = 'futbol-sala';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-cancha-azul.webp', 0, 2 FROM deportes WHERE slug = 'futbol-sala';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-portada-natacion.webp', 1, 0 FROM deportes WHERE slug = 'natacion';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-nat-04.webp', 0, 1 FROM deportes WHERE slug = 'natacion';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-nat-05.webp', 0, 2 FROM deportes WHERE slug = 'natacion';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-nat-06.webp', 0, 3 FROM deportes WHERE slug = 'natacion';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-nat-08.webp', 0, 4 FROM deportes WHERE slug = 'natacion';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-nat-09.webp', 0, 5 FROM deportes WHERE slug = 'natacion';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-nat-10.webp', 0, 6 FROM deportes WHERE slug = 'natacion';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-nat-11.webp', 0, 7 FROM deportes WHERE slug = 'natacion';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-nat-12.webp', 0, 8 FROM deportes WHERE slug = 'natacion';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-nat-13.webp', 0, 9 FROM deportes WHERE slug = 'natacion';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-nat-14.webp', 0, 10 FROM deportes WHERE slug = 'natacion';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-nat-15.webp', 0, 11 FROM deportes WHERE slug = 'natacion';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-nat-16.webp', 0, 12 FROM deportes WHERE slug = 'natacion';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-nat-17.webp', 0, 13 FROM deportes WHERE slug = 'natacion';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-nat-18.webp', 0, 14 FROM deportes WHERE slug = 'natacion';
INSERT IGNORE INTO fotos_deporte (deporte_id, archivo, es_portada, orden)
SELECT id, 'acad-nat-19.webp', 0, 15 FROM deportes WHERE slug = 'natacion';

INSERT IGNORE INTO hitos_historia (etiqueta, titulo, descripcion, orden) VALUES
  ('1977', 'La solicitud de fundación', 'El padre Pedro Zavala solicitó a la madre regional Matilde Tapia Cervantes la presencia de hermanas para fundar el Instituto, a petición de las familias de la Escuela Nuestra Señora de La Merced.', 1),
  ('EVOLUCIÓN', 'Inicio de las clases', 'En 1978 se aprobó la solicitud mediante el acuerdo N° 136. Las clases comenzaron el 3 de febrero con 36 estudiantes de primer curso, en jornada vespertina y en el edificio de la Escuela Nuestra Señora de La Merced.', 2),
  ('CRECIMIENTO', 'Primera piedra', 'El 19 de marzo de 1979 se colocó la primera piedra del edificio del Instituto Santa Clara. El acto fue realizado por el padre Pedro Zavala.', 3),
  ('ACTUALIDAD', 'Formación integral', 'Aulas, laboratorios, taller de actividades prácticas, sala audiovisual, biblioteca, salón de usos múltiples, capilla y áreas verdes.', 4);

-- ----------------------------------------------------------------------------
--  PRIMER USUARIO ADMINISTRADOR (hazlo una sola vez, con TU clave)
--  1) Genera el hash en una terminal:   php -r "echo password_hash('TuClaveSegura', PASSWORD_DEFAULT);"
--  2) Quita los «--» de abajo y pega el hash:
--
--  INSERT INTO usuarios (nombre, correo, clave_hash, rol)
--  VALUES ('Administrador', 'admin@institutosantaclara.edu.hn', 'PEGA_AQUI_EL_HASH', 'administrador');
-- ----------------------------------------------------------------------------
