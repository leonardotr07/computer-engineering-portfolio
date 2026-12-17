-- ============================================================================
-- EduCoders - Base de datos MySQL
-- Sistema de Información Web para la Gestión Integral de un Colegio Secundario
-- Versión: 3.0.1
--   Cambios respecto a 3.0:
--     - Se elimina evaluaciones.competencia_id (columna, FK e índice).
--       Motivo: la trazabilidad evaluación↔competencia requeriría una tabla
--       puente M:N (evaluaciones_competencias) si se quisiera soportar en el
--       futuro; para el alcance actual la competencia se cierra en
--       notas_competencia, que es la fuente de verdad bimestral.
--   (v3.0: apoderados: fecha de nacimiento en lugar de edad; la edad se calcula)
-- Motor objetivo: MySQL 8.0.16+
--
-- Decisión de herencia:
--   Class Table Inheritance / JOINED:
--   usuarios <- administradores | docentes | apoderados | estudiantes
--
-- Convenciones:
--   - Tablas y columnas en snake_case
--   - PK: id BIGINT UNSIGNED
--   - FK: <entidad_singular>_id
--   - Índices: idx_
--   - Unique: uq_
--   - Foreign keys: fk_
--
-- Importante:
--   Este script crea la estructura. No contiene datos personales ni contraseñas.
-- ============================================================================

SET NAMES utf8mb4;
SET time_zone = '-05:00';

CREATE DATABASE IF NOT EXISTS educoders
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE educoders;

SET FOREIGN_KEY_CHECKS = 0;

-- ============================================================================
-- 0. LIMPIEZA PARA REEJECUCIÓN EN DESARROLLO
-- ============================================================================

DROP VIEW IF EXISTS vw_usuarios_perfil;

DROP TABLE IF EXISTS detalles_auditoria;
DROP TABLE IF EXISTS auditorias;
DROP TABLE IF EXISTS logs_error;

DROP TABLE IF EXISTS detalles_reporte_inasistencia;
DROP TABLE IF EXISTS reportes_inasistencias;
DROP TABLE IF EXISTS asistencias_docente;
DROP TABLE IF EXISTS asistencias_estudiante;
DROP TABLE IF EXISTS sesiones_clase;
DROP TABLE IF EXISTS bloques_horario;
DROP TABLE IF EXISTS aulas;

DROP TABLE IF EXISTS notas_competencia;
DROP TABLE IF EXISTS libretas_notas;
DROP TABLE IF EXISTS notas;
DROP TABLE IF EXISTS evaluaciones;

DROP TABLE IF EXISTS devoluciones;
DROP TABLE IF EXISTS pagos;
DROP TABLE IF EXISTS compromisos_pago;
DROP TABLE IF EXISTS matriculas;
DROP TABLE IF EXISTS periodos_matricula;

DROP TABLE IF EXISTS asignaciones_curso;
DROP TABLE IF EXISTS competencias;
DROP TABLE IF EXISTS cursos;

DROP TABLE IF EXISTS secciones;
DROP TABLE IF EXISTS bimestres;
DROP TABLE IF EXISTS grados;
DROP TABLE IF EXISTS anios_academicos;

DROP TABLE IF EXISTS tokens_restablecimiento;
DROP TABLE IF EXISTS estudiantes;
DROP TABLE IF EXISTS apoderados;
DROP TABLE IF EXISTS docentes;
DROP TABLE IF EXISTS administradores;
DROP TABLE IF EXISTS usuarios;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- 1. GESTIÓN DE USUARIOS
--    Herencia JOINED / Class Table Inheritance
-- ============================================================================

CREATE TABLE usuarios (
    id                  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre              VARCHAR(80) NOT NULL,
    apellido_paterno    VARCHAR(80) NOT NULL,
    apellido_materno    VARCHAR(80) NULL,
    username            VARCHAR(60) NOT NULL,
    password_hash       VARCHAR(255) NULL, -- NULL hasta que el usuario obtiene su contraseña con el restablecimiento (HU-SAT-03); el administrador nunca la define y el registro no envía correo
    dni                 VARCHAR(20) NOT NULL,
    telefono            VARCHAR(20) NULL,
    email               VARCHAR(160) NOT NULL,
    fecha_creacion      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    activo              BOOLEAN NOT NULL DEFAULT TRUE,

    tipo_usuario        ENUM(
                            'ADMINISTRADOR',
                            'DOCENTE',
                            'APODERADO',
                            'ESTUDIANTE'
                        ) NOT NULL,

    CONSTRAINT pk_usuarios PRIMARY KEY (id),
    CONSTRAINT uq_usuario_username UNIQUE (username),
    CONSTRAINT uq_usuario_dni_tipo UNIQUE (dni, tipo_usuario),
    CONSTRAINT uq_usuario_email UNIQUE (email)
) ENGINE=InnoDB;

CREATE TABLE administradores (
    id BIGINT UNSIGNED NOT NULL,
    CONSTRAINT pk_administradores PRIMARY KEY (id),
    CONSTRAINT fk_administrador_usuario FOREIGN KEY (id) REFERENCES usuarios(id) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE docentes (
    id BIGINT UNSIGNED NOT NULL,
    CONSTRAINT pk_docentes PRIMARY KEY (id),
    CONSTRAINT fk_docente_usuario FOREIGN KEY (id) REFERENCES usuarios(id) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE apoderados (
    id                  BIGINT UNSIGNED NOT NULL,
    fecha_nacimiento    DATE NOT NULL, -- la edad no se guarda: se calcula a partir de esta fecha
    CONSTRAINT pk_apoderados PRIMARY KEY (id),
    CONSTRAINT fk_apoderado_usuario FOREIGN KEY (id) REFERENCES usuarios(id) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE estudiantes (
    id                  BIGINT UNSIGNED NOT NULL,
    fecha_nacimiento    DATE NOT NULL,
    codigo              VARCHAR(30) NOT NULL,
    apoderado_id        BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_estudiantes PRIMARY KEY (id),
    CONSTRAINT uq_estudiante_codigo UNIQUE (codigo),
    CONSTRAINT fk_estudiante_usuario FOREIGN KEY (id) REFERENCES usuarios(id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_estudiante_apoderado FOREIGN KEY (apoderado_id) REFERENCES apoderados(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_estudiante_apoderado ON estudiantes(apoderado_id);

CREATE TABLE tokens_restablecimiento (
    id                  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo_hash         VARCHAR(255) NOT NULL,
    fecha_generacion    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_expiracion    DATETIME NOT NULL,
    usado               BOOLEAN NOT NULL DEFAULT FALSE,
    intentos            SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    usuario_id          BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_tokens_restablecimiento PRIMARY KEY (id),
    CONSTRAINT uq_token_restablecimiento_codigo UNIQUE (codigo_hash),
    CONSTRAINT fk_token_restablecimiento_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE INDEX idx_token_restablecimiento_usuario ON tokens_restablecimiento(usuario_id);
CREATE INDEX idx_token_restablecimiento_vigente
    ON tokens_restablecimiento(usuario_id, usado, fecha_expiracion);

-- ============================================================================
-- 2. ESTRUCTURA ACADÉMICA: AÑO, BIMESTRES, GRADOS Y SECCIONES
-- ============================================================================

CREATE TABLE anios_academicos (
    id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    anio            SMALLINT UNSIGNED NOT NULL,
    fecha_inicio    DATE NOT NULL,
    fecha_fin       DATE NOT NULL,

    CONSTRAINT pk_anios_academicos PRIMARY KEY (id),
    CONSTRAINT uq_anio_academico_anio UNIQUE (anio),
    CONSTRAINT ck_anio_academico_fechas CHECK (fecha_fin >= fecha_inicio)
) ENGINE=InnoDB;

CREATE TABLE grados (
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre      VARCHAR(60) NOT NULL,
    CONSTRAINT pk_grados PRIMARY KEY (id),
    CONSTRAINT uq_grado_nombre UNIQUE (nombre)
) ENGINE=InnoDB;

CREATE TABLE bimestres (
    id                  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre              ENUM('BIM_1', 'BIM_2', 'BIM_3', 'BIM_4') NOT NULL,
    fecha_inicio        DATE NOT NULL,
    fecha_fin           DATE NOT NULL,
    anio_academico_id   BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_bimestres PRIMARY KEY (id),
    CONSTRAINT uq_bimestre_anio_nombre UNIQUE (anio_academico_id, nombre),
    CONSTRAINT ck_bimestre_fechas CHECK (fecha_fin >= fecha_inicio),
    CONSTRAINT fk_bimestre_anio_academico FOREIGN KEY (anio_academico_id) REFERENCES anios_academicos(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_bimestre_anio_academico ON bimestres(anio_academico_id);

CREATE TABLE secciones (
    id                  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre              VARCHAR(40) NOT NULL,
    capacidad_maxima    SMALLINT UNSIGNED NOT NULL,
    tutor_id            BIGINT UNSIGNED NULL,
    grado_id            BIGINT UNSIGNED NOT NULL,
    anio_academico_id   BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_secciones PRIMARY KEY (id),
    CONSTRAINT uq_seccion_grado_anio_nombre UNIQUE (grado_id, anio_academico_id, nombre),
    CONSTRAINT uq_seccion_tutor_anio UNIQUE (anio_academico_id, tutor_id),
    CONSTRAINT ck_seccion_capacidad CHECK (capacidad_maxima > 0),
    CONSTRAINT fk_seccion_tutor FOREIGN KEY (tutor_id) REFERENCES docentes(id) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_seccion_grado FOREIGN KEY (grado_id) REFERENCES grados(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_seccion_anio_academico FOREIGN KEY (anio_academico_id) REFERENCES anios_academicos(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_seccion_grado ON secciones(grado_id);
CREATE INDEX idx_seccion_anio_academico ON secciones(anio_academico_id);
CREATE INDEX idx_seccion_tutor ON secciones(tutor_id);

-- ============================================================================
-- 3. CURSOS, COMPETENCIAS Y ASIGNACIONES
-- ============================================================================

CREATE TABLE cursos (
    id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre          VARCHAR(120) NOT NULL,
    descripcion     VARCHAR(500) NULL,

    CONSTRAINT pk_cursos PRIMARY KEY (id),
    CONSTRAINT uq_curso_nombre UNIQUE (nombre)
) ENGINE=InnoDB;

CREATE TABLE competencias (
    id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre          VARCHAR(180) NOT NULL,
    descripcion     VARCHAR(1000) NULL,
    curso_id        BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_competencias PRIMARY KEY (id),
    CONSTRAINT uq_competencia_curso_nombre UNIQUE (curso_id, nombre),
    CONSTRAINT fk_competencia_curso FOREIGN KEY (curso_id) REFERENCES cursos(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_competencia_curso ON competencias(curso_id);

CREATE TABLE asignaciones_curso (
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    curso_id    BIGINT UNSIGNED NOT NULL,
    docente_id  BIGINT UNSIGNED NOT NULL,
    seccion_id  BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_asignaciones_curso PRIMARY KEY (id),
    CONSTRAINT uq_asignacion_curso_seccion UNIQUE (curso_id, seccion_id),
    CONSTRAINT fk_asignacion_curso FOREIGN KEY (curso_id) REFERENCES cursos(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_asignacion_docente FOREIGN KEY (docente_id) REFERENCES docentes(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_asignacion_seccion FOREIGN KEY (seccion_id) REFERENCES secciones(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_asignacion_docente ON asignaciones_curso(docente_id);
CREATE INDEX idx_asignacion_seccion ON asignaciones_curso(seccion_id);

-- ============================================================================
-- 4. MATRÍCULA
-- ============================================================================

CREATE TABLE periodos_matricula (
    id                  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    fecha_inicio        DATE NOT NULL,
    fecha_fin           DATE NOT NULL,
    anio_academico_id   BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_periodos_matricula PRIMARY KEY (id),
    CONSTRAINT uq_periodo_matricula_anio UNIQUE (anio_academico_id),
    CONSTRAINT ck_periodo_matricula_fechas CHECK (fecha_fin >= fecha_inicio),
    CONSTRAINT fk_periodo_matricula_anio FOREIGN KEY (anio_academico_id) REFERENCES anios_academicos(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE matriculas (
    id                  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    fecha_asignacion    DATE NOT NULL,
    estado              ENUM('PENDIENTE', 'CONFIRMADA', 'CANCELADA') NOT NULL DEFAULT 'PENDIENTE',
    estudiante_id       BIGINT UNSIGNED NOT NULL,
    seccion_id          BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_matriculas PRIMARY KEY (id),
    CONSTRAINT uq_matricula_estudiante_seccion UNIQUE (estudiante_id, seccion_id),
    CONSTRAINT fk_matricula_estudiante FOREIGN KEY (estudiante_id) REFERENCES estudiantes(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_matricula_seccion FOREIGN KEY (seccion_id) REFERENCES secciones(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_matricula_estudiante ON matriculas(estudiante_id);
CREATE INDEX idx_matricula_seccion ON matriculas(seccion_id);
CREATE INDEX idx_matricula_estado ON matriculas(estado);
CREATE INDEX idx_matricula_seccion_estado ON matriculas(seccion_id, estado);

-- ============================================================================
-- 5. COMPROMISOS DE PAGO, PAGOS Y DEVOLUCIONES
-- ============================================================================

CREATE TABLE compromisos_pago (
    id                  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    tipo_compromiso     ENUM('MATRICULA', 'PENSION') NOT NULL,
    mes                 ENUM('MARZO', 'ABRIL', 'MAYO', 'JUNIO', 'JULIO', 'AGOSTO', 'SETIEMBRE', 'OCTUBRE', 'NOVIEMBRE', 'DICIEMBRE') NULL,
    fecha_emision       DATE NOT NULL,
    monto_original      DECIMAL(10,2) NOT NULL,
    monto_mora          DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    estado              ENUM('PENDIENTE', 'PAGADO') NOT NULL DEFAULT 'PENDIENTE',
    matricula_id        BIGINT UNSIGNED NOT NULL,

    mes_clave           VARCHAR(12) GENERATED ALWAYS AS (COALESCE(mes, 'SIN_MES')) STORED,

    CONSTRAINT pk_compromisos_pago PRIMARY KEY (id),
    CONSTRAINT ck_compromiso_montos CHECK (monto_original >= 0 AND monto_mora >= 0),
    CONSTRAINT ck_compromiso_tipo_mes CHECK ((tipo_compromiso = 'MATRICULA' AND mes IS NULL) OR (tipo_compromiso = 'PENSION' AND mes IS NOT NULL)),
    CONSTRAINT uq_compromiso_matricula_tipo_mes UNIQUE (matricula_id, tipo_compromiso, mes_clave),
    CONSTRAINT fk_compromiso_matricula FOREIGN KEY (matricula_id) REFERENCES matriculas(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_compromiso_matricula ON compromisos_pago(matricula_id);
CREATE INDEX idx_compromiso_estado ON compromisos_pago(estado);

CREATE TABLE pagos (
    id                      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    fecha_registro          DATE NOT NULL,
    evidencia_url           VARCHAR(500) NULL,
    motivo                  VARCHAR(500) NULL,
    estado                  ENUM('PENDIENTE', 'REGISTRADO', 'VALIDADO', 'RECHAZADO') NOT NULL DEFAULT 'PENDIENTE',
    monto_pagado            DECIMAL(10,2) NOT NULL,
    usuario_validador_id    BIGINT UNSIGNED NULL,
    apoderado_pagador_id    BIGINT UNSIGNED NOT NULL,
    compromiso_id           BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_pagos PRIMARY KEY (id),
    CONSTRAINT ck_pago_monto CHECK (monto_pagado > 0),
    CONSTRAINT fk_pago_validador FOREIGN KEY (usuario_validador_id) REFERENCES administradores(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_pago_apoderado FOREIGN KEY (apoderado_pagador_id) REFERENCES apoderados(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_pago_compromiso FOREIGN KEY (compromiso_id) REFERENCES compromisos_pago(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_pago_compromiso ON pagos(compromiso_id);
CREATE INDEX idx_pago_apoderado ON pagos(apoderado_pagador_id);
CREATE INDEX idx_pago_validador ON pagos(usuario_validador_id);
CREATE INDEX idx_pago_estado ON pagos(estado);

CREATE TABLE devoluciones (
    id                  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    fecha_devolucion    DATE NOT NULL,
    monto               DECIMAL(10,2) NOT NULL,
    constancia_url      VARCHAR(500) NULL,
    fecha_registro      DATE NOT NULL,
    motivo              VARCHAR(500) NULL,
    matricula_id        BIGINT UNSIGNED NOT NULL,
    admin_pagador_id    BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_devoluciones PRIMARY KEY (id),
    CONSTRAINT uq_devolucion_matricula UNIQUE (matricula_id),
    CONSTRAINT ck_devolucion_monto CHECK (monto > 0),
    CONSTRAINT fk_devolucion_matricula FOREIGN KEY (matricula_id) REFERENCES matriculas(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_devolucion_admin FOREIGN KEY (admin_pagador_id) REFERENCES administradores(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_devolucion_admin ON devoluciones(admin_pagador_id);

-- ============================================================================
-- 6. EVALUACIÓN ACADÉMICA
-- ============================================================================

CREATE TABLE evaluaciones (
    id                      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre                  VARCHAR(160) NOT NULL,
    descripcion             VARCHAR(1000) NULL,
    fecha                   DATE NOT NULL,
    asignacion_curso_id     BIGINT UNSIGNED NOT NULL,
    bimestre_id             BIGINT UNSIGNED NOT NULL,
    -- NOTA (v3.0.1): se eliminó competencia_id. Si en el futuro se requiere
    -- trazabilidad evaluación↔competencia, debe modelarse como M:N mediante una
    -- tabla puente (evaluaciones_competencias). Hoy la competencia se cierra
    -- en notas_competencia, que es la fuente de verdad bimestral por competencia.

    CONSTRAINT pk_evaluaciones PRIMARY KEY (id),
    CONSTRAINT fk_evaluacion_asignacion FOREIGN KEY (asignacion_curso_id) REFERENCES asignaciones_curso(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_evaluacion_bimestre FOREIGN KEY (bimestre_id) REFERENCES bimestres(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_evaluacion_asignacion ON evaluaciones(asignacion_curso_id);
CREATE INDEX idx_evaluacion_bimestre ON evaluaciones(bimestre_id);

CREATE TABLE notas (
    id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    valor           ENUM('AD', 'A', 'B', 'C') NOT NULL,
    fecha_registro  DATE NOT NULL,
    estudiante_id   BIGINT UNSIGNED NOT NULL,
    evaluacion_id   BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_notas PRIMARY KEY (id),
    CONSTRAINT uq_nota_estudiante_evaluacion UNIQUE (estudiante_id, evaluacion_id),
    CONSTRAINT fk_nota_estudiante FOREIGN KEY (estudiante_id) REFERENCES estudiantes(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_nota_evaluacion FOREIGN KEY (evaluacion_id) REFERENCES evaluaciones(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_nota_estudiante ON notas(estudiante_id);
CREATE INDEX idx_nota_evaluacion ON notas(evaluacion_id);

CREATE TABLE libretas_notas (
    id                          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    fecha_generacion            DATE NULL,
    estado                      ENUM('GENERADA', 'PENDIENTE') NOT NULL DEFAULT 'PENDIENTE',
    estudiante_id               BIGINT UNSIGNED NOT NULL,
    bimestre_id                 BIGINT UNSIGNED NOT NULL,
    comentarios_finales_tutor   VARCHAR(2000) NULL,

    CONSTRAINT pk_libretas_notas PRIMARY KEY (id),
    CONSTRAINT uq_libreta_estudiante_bimestre UNIQUE (estudiante_id, bimestre_id),
    CONSTRAINT fk_libreta_estudiante FOREIGN KEY (estudiante_id) REFERENCES estudiantes(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_libreta_bimestre FOREIGN KEY (bimestre_id) REFERENCES bimestres(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_libreta_estudiante ON libretas_notas(estudiante_id);
CREATE INDEX idx_libreta_bimestre ON libretas_notas(bimestre_id);

CREATE TABLE notas_competencia (
    id                      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    valor                   ENUM('AD', 'A', 'B', 'C') NOT NULL,
    fecha_registro          DATE NOT NULL,
    descripcion             VARCHAR(1000) NULL,
    conclusion_descriptiva  VARCHAR(2000) NULL,
    estudiante_id           BIGINT UNSIGNED NOT NULL,
    bimestre_id             BIGINT UNSIGNED NOT NULL,
    competencia_id          BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_notas_competencia PRIMARY KEY (id),
    CONSTRAINT uq_nota_competencia_estudiante_bimestre UNIQUE (estudiante_id, bimestre_id, competencia_id),
    CONSTRAINT fk_nota_competencia_estudiante FOREIGN KEY (estudiante_id) REFERENCES estudiantes(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_nota_competencia_bimestre FOREIGN KEY (bimestre_id) REFERENCES bimestres(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_nota_competencia_competencia FOREIGN KEY (competencia_id) REFERENCES competencias(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_nota_competencia_estudiante ON notas_competencia(estudiante_id);
CREATE INDEX idx_nota_competencia_bimestre ON notas_competencia(bimestre_id);
CREATE INDEX idx_nota_competencia_competencia ON notas_competencia(competencia_id);

-- ============================================================================
-- 7. HORARIOS Y SESIONES DE CLASE
-- ============================================================================

CREATE TABLE aulas (
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre      VARCHAR(80) NOT NULL,
    capacidad   SMALLINT UNSIGNED NOT NULL,

    CONSTRAINT pk_aulas PRIMARY KEY (id),
    CONSTRAINT uq_aula_nombre UNIQUE (nombre),
    CONSTRAINT ck_aula_capacidad CHECK (capacidad > 0)
) ENGINE=InnoDB;

CREATE TABLE bloques_horario (
    id                      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    dia_semana              ENUM('LUNES', 'MARTES', 'MIERCOLES', 'JUEVES', 'VIERNES') NOT NULL,
    hora_inicio             TIME NOT NULL,
    hora_fin                TIME NOT NULL,
    aula_id                 BIGINT UNSIGNED NOT NULL,
    asignacion_curso_id     BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_bloques_horario PRIMARY KEY (id),
    CONSTRAINT ck_bloque_horario_horas CHECK (hora_fin > hora_inicio),
    CONSTRAINT uq_bloque_asignacion_dia_horas UNIQUE (asignacion_curso_id, dia_semana, hora_inicio, hora_fin),
    CONSTRAINT fk_bloque_aula FOREIGN KEY (aula_id) REFERENCES aulas(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_bloque_asignacion FOREIGN KEY (asignacion_curso_id) REFERENCES asignaciones_curso(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_bloque_aula_dia_hora ON bloques_horario(aula_id, dia_semana, hora_inicio, hora_fin);
CREATE INDEX idx_bloque_asignacion ON bloques_horario(asignacion_curso_id);

CREATE TABLE sesiones_clase (
    id                  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    fecha               DATE NOT NULL,
    hora_inicio         DATETIME NOT NULL,
    hora_fin            DATETIME NOT NULL,
    estado              ENUM('PROGRAMADA', 'ACTIVA', 'FINALIZADA', 'OMITIDA') NOT NULL DEFAULT 'PROGRAMADA',
    bloque_horario_id   BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_sesiones_clase PRIMARY KEY (id),
    CONSTRAINT ck_sesion_clase_horas CHECK (hora_fin > hora_inicio),
    CONSTRAINT uq_sesion_bloque_fecha UNIQUE (bloque_horario_id, fecha),
    CONSTRAINT fk_sesion_bloque FOREIGN KEY (bloque_horario_id) REFERENCES bloques_horario(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_sesion_fecha ON sesiones_clase(fecha);
CREATE INDEX idx_sesion_estado ON sesiones_clase(estado);
CREATE INDEX idx_sesion_estado_inicio_fin
    ON sesiones_clase(estado, hora_inicio, hora_fin);

-- ============================================================================
-- 8. ASISTENCIA Y REPORTES DE INASISTENCIA
-- ============================================================================

CREATE TABLE asistencias_estudiante (
    id                  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    fecha_hora_registro DATETIME NOT NULL,
    estado              ENUM('PRESENTE', 'FALTA', 'TARDANZA', 'JUSTIFICADA') NOT NULL,
    observaciones       VARCHAR(1000) NULL,
    sesion_clase_id     BIGINT UNSIGNED NOT NULL,
    estudiante_id       BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_asistencias_estudiante PRIMARY KEY (id),
    CONSTRAINT uq_asistencia_estudiante_sesion UNIQUE (sesion_clase_id, estudiante_id),
    CONSTRAINT fk_asistencia_estudiante_sesion FOREIGN KEY (sesion_clase_id) REFERENCES sesiones_clase(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_asistencia_estudiante_estudiante FOREIGN KEY (estudiante_id) REFERENCES estudiantes(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_asistencia_estudiante_estudiante ON asistencias_estudiante(estudiante_id);
CREATE INDEX idx_asistencia_estudiante_estado ON asistencias_estudiante(estado);

CREATE TABLE asistencias_docente (
    id                  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    fecha_hora_registro DATETIME NOT NULL,
    estado              ENUM('PRESENTE', 'FALTA', 'TARDANZA', 'JUSTIFICADA') NOT NULL,
    docente_id          BIGINT UNSIGNED NOT NULL,
    sesion_clase_id     BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_asistencias_docente PRIMARY KEY (id),
    CONSTRAINT uq_asistencia_docente_sesion UNIQUE (sesion_clase_id),
    CONSTRAINT fk_asistencia_docente_docente FOREIGN KEY (docente_id) REFERENCES docentes(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_asistencia_docente_sesion FOREIGN KEY (sesion_clase_id) REFERENCES sesiones_clase(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_asistencia_docente_docente ON asistencias_docente(docente_id);

CREATE TABLE reportes_inasistencias (
    id                  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    fecha_emision       DATE NOT NULL,
    rango_inicio        DATE NOT NULL,
    rango_fin           DATE NOT NULL,
    comentario          VARCHAR(2000) NULL,
    estudiante_id       BIGINT UNSIGNED NOT NULL,
    docente_emisor_id   BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_reportes_inasistencias PRIMARY KEY (id),
    CONSTRAINT ck_reporte_inasistencia_rango CHECK (rango_fin >= rango_inicio),
    CONSTRAINT fk_reporte_inasistencia_estudiante FOREIGN KEY (estudiante_id) REFERENCES estudiantes(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_reporte_inasistencia_docente FOREIGN KEY (docente_emisor_id) REFERENCES docentes(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_reporte_inasistencia_estudiante ON reportes_inasistencias(estudiante_id);
CREATE INDEX idx_reporte_inasistencia_docente ON reportes_inasistencias(docente_emisor_id);

CREATE TABLE detalles_reporte_inasistencia (
    id                          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    fecha_falta                 DATE NOT NULL,
    observacion                 VARCHAR(1000) NULL,
    estado                      ENUM('PRESENTE', 'FALTA', 'TARDANZA', 'JUSTIFICADA') NOT NULL,
    asistencia_referenciada_id  BIGINT UNSIGNED NOT NULL,
    reporte_inasistencia_id     BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_detalles_reporte_inasistencia PRIMARY KEY (id),
    CONSTRAINT uq_detalle_reporte_asistencia UNIQUE (reporte_inasistencia_id, asistencia_referenciada_id),
    CONSTRAINT fk_detalle_reporte_asistencia FOREIGN KEY (asistencia_referenciada_id) REFERENCES asistencias_estudiante(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_detalle_reporte_reporte FOREIGN KEY (reporte_inasistencia_id) REFERENCES reportes_inasistencias(id) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE INDEX idx_detalle_reporte_asistencia ON detalles_reporte_inasistencia(asistencia_referenciada_id);

-- ============================================================================
-- 9. SEGURIDAD, AUDITORÍA Y LOG DE ERRORES
-- ============================================================================

CREATE TABLE auditorias (
    id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    fecha_hora      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    usuario_id      BIGINT UNSIGNED NULL,
    categoria       VARCHAR(60) NOT NULL, -- Agregado para cumplir filtro HU-SAT-04
    accion          VARCHAR(60) NOT NULL,
    entidad         VARCHAR(100) NOT NULL,
    entidad_id      BIGINT UNSIGNED NULL,
    descripcion     VARCHAR(1000) NULL,

    CONSTRAINT pk_auditorias PRIMARY KEY (id),
    CONSTRAINT fk_auditoria_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE INDEX idx_auditoria_usuario_fecha ON auditorias(usuario_id, fecha_hora);
CREATE INDEX idx_auditoria_entidad ON auditorias(entidad, entidad_id);
CREATE INDEX idx_auditoria_categoria_fecha ON auditorias(categoria, fecha_hora);

CREATE TABLE detalles_auditoria (
    id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    auditoria_id    BIGINT UNSIGNED NOT NULL,
    campo           VARCHAR(120) NOT NULL,
    valor_anterior  TEXT NULL,
    valor_nuevo     TEXT NULL,

    CONSTRAINT pk_detalles_auditoria PRIMARY KEY (id),
    CONSTRAINT fk_detalle_auditoria_auditoria FOREIGN KEY (auditoria_id) REFERENCES auditorias(id) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE INDEX idx_detalle_auditoria_auditoria ON detalles_auditoria(auditoria_id);

CREATE TABLE logs_error (
    id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    fecha_hora      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    usuario_id      BIGINT UNSIGNED NULL,
    modulo          VARCHAR(60) NOT NULL,
    tipo_error      VARCHAR(160) NOT NULL,
    mensaje         VARCHAR(2000) NOT NULL,
    detalle         TEXT NULL,
    endpoint        VARCHAR(500) NULL,
    metodo_http     VARCHAR(10) NULL,
    codigo_estado   SMALLINT UNSIGNED NULL,

    CONSTRAINT pk_logs_error PRIMARY KEY (id),
    CONSTRAINT fk_log_error_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON UPDATE CASCADE ON DELETE SET NULL,
    -- HU-SAT-06: el tipo de error es una clasificación cerrada de tres valores
    CONSTRAINT ck_log_error_tipo CHECK (tipo_error IN ('Excepción no controlada', 'Proceso automático', 'Notificación por correo'))
) ENGINE=InnoDB;

CREATE INDEX idx_log_error_fecha ON logs_error(fecha_hora);
CREATE INDEX idx_log_error_usuario ON logs_error(usuario_id);
CREATE INDEX idx_log_error_modulo ON logs_error(modulo);

-- ============================================================================
-- 10. VISTA DE APOYO
-- ============================================================================

CREATE OR REPLACE VIEW vw_usuarios_perfil AS
SELECT
    u.id,
    u.nombre,
    u.apellido_paterno,
    u.apellido_materno,
    u.username,
    u.email,
    u.dni,
    u.telefono,
    u.activo,
    u.tipo_usuario,
    e.codigo AS codigo_estudiante,
    e.fecha_nacimiento,
    e.apoderado_id
FROM usuarios u
LEFT JOIN estudiantes e ON e.id = u.id;

-- ============================================================================
-- 11. TRIGGERS (Auditoria y log de errores -> inmutabilidad)
-- ============================================================================

DELIMITER $$

CREATE TRIGGER trg_auditorias_no_update
BEFORE UPDATE ON auditorias
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Los registros de auditoría son inmutables: UPDATE no permitido.';
END$$

CREATE TRIGGER trg_auditorias_no_delete
BEFORE DELETE ON auditorias
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Los registros de auditoría son inmutables: DELETE no permitido.';
END$$

CREATE TRIGGER trg_detalles_auditoria_no_update
BEFORE UPDATE ON detalles_auditoria
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Los detalles de auditoría son inmutables: UPDATE no permitido.';
END$$

CREATE TRIGGER trg_detalles_auditoria_no_delete
BEFORE DELETE ON detalles_auditoria
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Los detalles de auditoría son inmutables: DELETE no permitido.';
END$$

-- HU-SAT-06, Esc. 5: el log de errores también es de solo lectura
CREATE TRIGGER trg_logs_error_no_update
BEFORE UPDATE ON logs_error
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Los registros del log de errores son inmutables: UPDATE no permitido.';
END$$

CREATE TRIGGER trg_logs_error_no_delete
BEFORE DELETE ON logs_error
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Los registros del log de errores son inmutables: DELETE no permitido.';
END$$

DELIMITER ;