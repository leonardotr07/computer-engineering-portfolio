-- ============================================================================
-- Scripts_Inserts_Educoders_v4.3.sql
-- Base: v4.2 + años 2025/2026/2027 completos, bimestres 2025 y 2026 (I-IV),
-- descripciones de cursos y competencias por curso.
-- Requiere tablas v3.0.1 vacías en la base de pruebas.
-- ============================================================================
USE educoders;

-- ============================================================================
-- 1. LIMPIEZA (opcional, útil para reejecutar)
-- ============================================================================
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE detalles_auditoria;
TRUNCATE TABLE auditorias;
TRUNCATE TABLE logs_error;
TRUNCATE TABLE detalles_reporte_inasistencia;
TRUNCATE TABLE reportes_inasistencias;
TRUNCATE TABLE asistencias_docente;
TRUNCATE TABLE asistencias_estudiante;
TRUNCATE TABLE sesiones_clase;
TRUNCATE TABLE bloques_horario;
TRUNCATE TABLE aulas;
TRUNCATE TABLE notas_competencia;
TRUNCATE TABLE libretas_notas;
TRUNCATE TABLE notas;
TRUNCATE TABLE evaluaciones;
TRUNCATE TABLE devoluciones;
TRUNCATE TABLE pagos;
TRUNCATE TABLE compromisos_pago;
TRUNCATE TABLE matriculas;
TRUNCATE TABLE periodos_matricula;
TRUNCATE TABLE asignaciones_curso;
TRUNCATE TABLE competencias;
TRUNCATE TABLE cursos;
TRUNCATE TABLE secciones;
TRUNCATE TABLE bimestres;
TRUNCATE TABLE grados;
TRUNCATE TABLE anios_academicos;
TRUNCATE TABLE tokens_restablecimiento;
TRUNCATE TABLE estudiantes;
TRUNCATE TABLE apoderados;
TRUNCATE TABLE docentes;
TRUNCATE TABLE administradores;
TRUNCATE TABLE usuarios;

USE educoders;
SET NAMES utf8mb4;
SET SESSION FOREIGN_KEY_CHECKS = 1;
START TRANSACTION;

-- ============================================================================
-- 2. USUARIOS (Contraseña para todos: 123456)
-- ============================================================================
INSERT INTO usuarios (id, nombre, apellido_paterno, apellido_materno, username, password_hash, dni, telefono, email, tipo_usuario, activo) 
VALUES (1, 'Admin', 'Sistema', 'EduCoders', 'admin', '$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.', '10000001', '999999999', 'admin@educoders.test', 'ADMINISTRADOR', TRUE);

INSERT INTO usuarios (id, nombre, apellido_paterno, apellido_materno, username, password_hash, dni, telefono, email, tipo_usuario, activo) 
VALUES (2, 'Juan', 'Perez', 'Lopez', 'juan', '$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.', '20000002', '988888881', 'juan.perez@educoders.test', 'DOCENTE', TRUE);

INSERT INTO usuarios (id, nombre, apellido_paterno, apellido_materno, username, password_hash, dni, telefono, email, tipo_usuario, activo) 
VALUES (3, 'Maria', 'Gomez', 'Silva', 'maria', '$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.', '30000003', '988888882', 'maria.gomez@educoders.test', 'DOCENTE', TRUE);

INSERT INTO usuarios (id, nombre, apellido_paterno, apellido_materno, username, password_hash, dni, telefono, email, tipo_usuario, activo) 
VALUES (4, 'Carlos', 'Ramirez', 'Torres', 'carlos', '$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.', '40000004', '977777771', 'carlos.ramirez@educoders.test', 'APODERADO', TRUE);

INSERT INTO usuarios (id, nombre, apellido_paterno, apellido_materno, username, password_hash, dni, telefono, email, tipo_usuario, activo) 
VALUES (5, 'Luis', 'Ramirez', 'Torres', 'luis', '$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.', '50000005', NULL, 'luis.ramirez@test.local', 'ESTUDIANTE', TRUE);

INSERT INTO usuarios (id, nombre, apellido_paterno, apellido_materno, username, password_hash, dni, telefono, email, tipo_usuario, activo) 
VALUES (6, 'Ana', 'Ramirez', 'Torres', 'ana', '$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.', '60000006', NULL, 'ana.ramirez@test.local', 'ESTUDIANTE', TRUE);

-- 2.1 PERFILES (Herencia JOINED)
INSERT INTO administradores (id) VALUES (1);
INSERT INTO docentes (id) VALUES (2);
INSERT INTO docentes (id) VALUES (3);
INSERT INTO apoderados (id, fecha_nacimiento) VALUES (4, '1986-03-12');
INSERT INTO estudiantes (id, fecha_nacimiento, codigo, apoderado_id) VALUES (5, '2010-05-15', 'EST-001', 4);
INSERT INTO estudiantes (id, fecha_nacimiento, codigo, apoderado_id) VALUES (6, '2011-08-20', 'EST-002', 4);

-- 2.1.1 APODERADOS Y ESTUDIANTES ADICIONALES PARA DEMO
INSERT INTO usuarios (id, nombre, apellido_paterno, apellido_materno, username, password_hash, dni, telefono, email, tipo_usuario, activo) VALUES
(30, 'Patricia', 'Flores', 'Quispe', 'patricia', '$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.', '30000030', '900000030', 'patricia.flores@test.local', 'APODERADO', TRUE),
(31, 'Diego', 'Flores', 'Quispe', 'diego', '$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.', '30000031', NULL, 'diego.flores@test.dev', 'ESTUDIANTE', TRUE),
(32, 'Valeria', 'Flores', 'Quispe', 'valeria', '$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.', '30000032', NULL, 'valeria.flores@educoders.test', 'ESTUDIANTE', TRUE),
(33, 'Jorge', 'Salazar', 'Mendoza', 'jorge', '$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.', '30000033', '900000033', 'jorge.salazar@educoders.test', 'APODERADO', TRUE),
(34, 'Camila', 'Salazar', 'Rojas', 'camila', '$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.', '30000034', NULL, 'camila.salazar@test.local', 'ESTUDIANTE', TRUE),
(35, 'Mateo', 'Salazar', 'Rojas', 'mateo', '$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.', '30000035', NULL, 'mateo.salazar@test.dev', 'ESTUDIANTE', TRUE),
(36, 'Lucia', 'Salazar', 'Rojas', 'lucia', '$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.', '30000036', NULL, 'lucia.salazar@example.test', 'ESTUDIANTE', TRUE);

INSERT INTO apoderados (id, fecha_nacimiento) VALUES
(30, '1985-07-14'),
(33, '1982-11-03');

INSERT INTO estudiantes (id, fecha_nacimiento, codigo, apoderado_id) VALUES
(31, '2011-01-10', 'EST-030', 30),
(32, '2012-04-22', 'EST-031', 30),
(34, '2010-09-05', 'EST-032', 33),
(35, '2011-12-18', 'EST-033', 33),
(36, '2013-02-27', 'EST-034', 33);

-- 2.2 TOKENS
INSERT INTO tokens_restablecimiento
    (id, codigo_hash, fecha_generacion, fecha_expiracion, usado, intentos, usuario_id)
VALUES
    (1,
     '$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.',
     '2026-01-01 00:00:00',
     '2027-12-31 23:59:59',
     FALSE,
     0,
     4);

-- ============================================================================
-- 3. ESTRUCTURA ACADÉMICA
-- ============================================================================
-- Años académicos: 2027 (ID 1), 2026 (ID 2) y 2025 (ID 3)
INSERT INTO anios_academicos (id, anio, fecha_inicio, fecha_fin) VALUES 
(1, 2027, '2027-03-01', '2027-12-28'),
(2, 2026, '2026-03-01', '2026-12-28'),
(3, 2025, '2025-03-01', '2025-12-28');

-- Grados de secundaria (1ro a 5to)
INSERT INTO grados (id, nombre) VALUES 
(1, '1er Grado de Secundaria'),
(2, '2do Grado de Secundaria'),
(3, '3er Grado de Secundaria'),
(4, '4to Grado de Secundaria'),
(5, '5to Grado de Secundaria');

-- Bimestres 2027 (IDs 1 y 2) — planificación parcial del año
INSERT INTO bimestres (id, nombre, fecha_inicio, fecha_fin, anio_academico_id) 
VALUES (1, 'BIM_1', '2027-03-01', '2027-05-15', 1);
INSERT INTO bimestres (id, nombre, fecha_inicio, fecha_fin, anio_academico_id) 
VALUES (2, 'BIM_2', '2027-05-16', '2027-07-30', 1);

-- Bimestres 2026 (IDs 3 a 6)
-- BIM_4 2026 (id=6) es el VIGENTE del sistema (Oct 16 – Dic 15, 2026).
INSERT INTO bimestres (id, nombre, fecha_inicio, fecha_fin, anio_academico_id) 
VALUES (3, 'BIM_1', '2026-03-01', '2026-05-15', 2);
INSERT INTO bimestres (id, nombre, fecha_inicio, fecha_fin, anio_academico_id) 
VALUES (4, 'BIM_2', '2026-05-16', '2026-07-30', 2);
INSERT INTO bimestres (id, nombre, fecha_inicio, fecha_fin, anio_academico_id) 
VALUES (5, 'BIM_3', '2026-08-01', '2026-10-15', 2);
INSERT INTO bimestres (id, nombre, fecha_inicio, fecha_fin, anio_academico_id) 
VALUES (6, 'BIM_4', '2026-10-16', '2026-12-15', 2);

-- Bimestres 2025 (IDs 7 a 10) — año cerrado
INSERT INTO bimestres (id, nombre, fecha_inicio, fecha_fin, anio_academico_id) 
VALUES (7, 'BIM_1', '2025-03-01', '2025-05-15', 3);
INSERT INTO bimestres (id, nombre, fecha_inicio, fecha_fin, anio_academico_id) 
VALUES (8, 'BIM_2', '2025-05-16', '2025-07-30', 3);
INSERT INTO bimestres (id, nombre, fecha_inicio, fecha_fin, anio_academico_id) 
VALUES (9, 'BIM_3', '2025-08-01', '2025-10-15', 3);
INSERT INTO bimestres (id, nombre, fecha_inicio, fecha_fin, anio_academico_id) 
VALUES (10, 'BIM_4', '2025-10-16', '2025-12-15', 3);

-- Secciones 2027 (IDs 1 y 2)
INSERT INTO secciones (id, nombre, capacidad_maxima, tutor_id, grado_id, anio_academico_id) 
VALUES (1, 'A', 30, 3, 1, 1);
INSERT INTO secciones (id, nombre, capacidad_maxima, tutor_id, grado_id, anio_academico_id) 
VALUES (2, 'B', 30, NULL, 1, 1);

-- Secciones 2026 (IDs 3 y 4)
INSERT INTO secciones (id, nombre, capacidad_maxima, tutor_id, grado_id, anio_academico_id) 
VALUES (3, 'A', 30, 3, 1, 2);
INSERT INTO secciones (id, nombre, capacidad_maxima, tutor_id, grado_id, anio_academico_id) 
VALUES (4, 'B', 30, NULL, 1, 2);

-- PERIODOS DE MATRÍCULA (uno por año)
INSERT INTO periodos_matricula (id, fecha_inicio, fecha_fin, anio_academico_id) 
VALUES (1, '2026-10-01', '2027-02-28', 1);
INSERT INTO periodos_matricula (id, fecha_inicio, fecha_fin, anio_academico_id) 
VALUES (2, '2025-10-01', '2026-02-28', 2);
INSERT INTO periodos_matricula (id, fecha_inicio, fecha_fin, anio_academico_id) 
VALUES (3, '2024-10-01', '2025-02-28', 3);

-- ============================================================================
-- 4. CURSOS Y COMPETENCIAS
-- ============================================================================
INSERT INTO cursos (id, nombre, descripcion) VALUES
(1, 'Matemáticas', 'Curso orientado al desarrollo del razonamiento matemático y la resolución de problemas.'),
(2, 'Comunicación', 'Desarrolla competencias relacionadas con la comprensión y producción de textos.'),
(3, 'Ciencias Sociales', 'Promueve el análisis crítico de la historia, la geografía y la ciudadanía activa.'),
(4, 'Ciencia y Tecnología', 'Fomenta la indagación científica a través de experimentos y el análisis de fenómenos naturales.'),
(5, 'Inglés', 'Fortalece las habilidades comunicativas en inglés a través de textos y conversaciones.'),
(6, 'Educación Física', 'Promueve el bienestar físico, la salud integral y la práctica deportiva responsable.'),
(7, 'Arte y Cultura', 'Estimula la expresión artística y la apreciación de manifestaciones culturales del Perú.');

-- 4.1 COMPETENCIAS EXISTENTES (v4.2)
INSERT INTO competencias (id, nombre, descripcion, curso_id) VALUES
(1, 'Resuelve problemas de cantidad', 'Aplica estrategias de cálculo y razonamiento matemático.', 1),
(2, 'Se comunica oralmente en su lengua materna', 'Expresa ideas de forma clara y coherente.', 2);

-- 4.2 COMPETENCIAS NUEVAS (v4.3)

-- Matemáticas (curso_id = 1)
INSERT INTO competencias (id, nombre, descripcion, curso_id) VALUES
(3, 'Resuelve problemas de regularidad, equivalencia y cambio',
    'Describe relaciones entre magnitudes y resuelve ecuaciones e inecuaciones.', 1),
(4, 'Resuelve problemas de forma, movimiento y localización',
    'Describe trayectorias y formas geométricas, y resuelve problemas de medida.', 1),
(5, 'Resuelve problemas de gestión de datos e incertidumbre',
    'Recolecta, procesa y analiza datos para tomar decisiones.', 1);

-- Comunicación (curso_id = 2)
INSERT INTO competencias (id, nombre, descripcion, curso_id) VALUES
(6, 'Lee diversos tipos de textos escritos en su lengua materna',
    'Comprende e interpreta textos escritos de diversa complejidad.', 2),
(7, 'Escribe diversos tipos de textos en su lengua materna',
    'Produce textos escritos adecuados a su propósito comunicativo.', 2);

-- Ciencias Sociales (curso_id = 3)
INSERT INTO competencias (id, nombre, descripcion, curso_id) VALUES
(8, 'Construye interpretaciones históricas',
    'Interpreta críticamente fuentes diversas y comprende el tiempo histórico.', 3),
(9, 'Gestiona responsablemente el espacio y el ambiente',
    'Comprende las relaciones entre elementos naturales y sociales y actúa sobre el ambiente.', 3),
(10, 'Gestiona responsablemente los recursos económicos',
    'Comprende el funcionamiento del sistema económico y financiero.', 3);

-- Ciencia y Tecnología (curso_id = 4)
INSERT INTO competencias (id, nombre, descripcion, curso_id) VALUES
(11, 'Indaga mediante métodos científicos para construir conocimientos',
    'Plantea preguntas, hipótesis y experimentos para comprender fenómenos naturales.', 4),
(12, 'Explica el mundo físico basándose en conocimientos sobre los seres vivos, materia y energía, biodiversidad, Tierra y universo',
    'Comprende y explica fenómenos naturales y sus relaciones.', 4),
(13, 'Diseña y construye soluciones tecnológicas para resolver problemas de su entorno',
    'Aplica conocimientos científicos para crear soluciones tecnológicas.', 4);

-- Inglés (curso_id = 5)
INSERT INTO competencias (id, nombre, descripcion, curso_id) VALUES
(14, 'Se comunica oralmente en inglés como lengua extranjera',
    'Expresa ideas oralmente en inglés en situaciones cotidianas.', 5),
(15, 'Lee diversos tipos de textos escritos en inglés',
    'Comprende textos escritos en inglés de diversa complejidad.', 5),
(16, 'Escribe diversos tipos de textos en inglés',
    'Produce textos escritos en inglés con propósitos comunicativos.', 5);

-- Educación Física (curso_id = 6)
INSERT INTO competencias (id, nombre, descripcion, curso_id) VALUES
(17, 'Se desenvuelve de manera autónoma a través de su motricidad',
    'Desarrolla habilidades motrices y expresivas en diversas situaciones.', 6),
(18, 'Asume una vida saludable',
    'Practica hábitos de alimentación, higiene y actividad física para su bienestar.', 6),
(19, 'Interactúa a través de sus habilidades sociomotrices',
    'Participa en actividades físicas y deportivas cooperando con otros.', 6);

-- Arte y Cultura (curso_id = 7)
INSERT INTO competencias (id, nombre, descripcion, curso_id) VALUES
(20, 'Aprecia de manera crítica manifestaciones artístico-culturales',
    'Observa, analiza y valora manifestaciones artísticas y culturales.', 7),
(21, 'Crea proyectos desde los lenguajes artísticos',
    'Explora y crea proyectos usando diversos lenguajes artísticos.', 7);

-- Asignaciones 2027
INSERT INTO asignaciones_curso (id, curso_id, docente_id, seccion_id) VALUES (1, 1, 2, 1);
INSERT INTO asignaciones_curso (id, curso_id, docente_id, seccion_id) VALUES (2, 2, 3, 1);

-- Asignaciones 2026
INSERT INTO asignaciones_curso (id, curso_id, docente_id, seccion_id) VALUES (3, 1, 2, 3);
INSERT INTO asignaciones_curso (id, curso_id, docente_id, seccion_id) VALUES (4, 1, 2, 4);

-- ============================================================================
-- 5. MATRÍCULAS, PAGOS Y DEVOLUCIONES
-- ============================================================================
-- Matrículas 2027
INSERT INTO matriculas (id, fecha_asignacion, estado, estudiante_id, seccion_id) 
VALUES (1, '2027-02-01', 'CONFIRMADA', 5, 1);
INSERT INTO matriculas (id, fecha_asignacion, estado, estudiante_id, seccion_id) 
VALUES (2, '2027-02-01', 'CANCELADA', 6, 1);

-- Matrículas 2026
INSERT INTO matriculas (id, fecha_asignacion, estado, estudiante_id, seccion_id) 
VALUES (3, '2026-02-01', 'CONFIRMADA', 5, 3);
INSERT INTO matriculas (id, fecha_asignacion, estado, estudiante_id, seccion_id) 
VALUES (4, '2026-02-01', 'CONFIRMADA', 6, 3);

-- Compromisos de pago
INSERT INTO compromisos_pago (id, tipo_compromiso, mes, fecha_emision, monto_original, monto_mora, estado, matricula_id) 
VALUES (1, 'MATRICULA', NULL, '2027-01-20', 500.00, 0.00, 'PAGADO', 1);
INSERT INTO compromisos_pago (id, tipo_compromiso, mes, fecha_emision, monto_original, monto_mora, estado, matricula_id) 
VALUES (2, 'PENSION', 'MARZO', '2027-03-01', 300.00, 0.00, 'PENDIENTE', 1);
INSERT INTO compromisos_pago (id, tipo_compromiso, mes, fecha_emision, monto_original, monto_mora, estado, matricula_id) 
VALUES (3, 'MATRICULA', NULL, '2027-01-20', 500.00, 0.00, 'PAGADO', 2);

-- Pagos
INSERT INTO pagos (id, fecha_registro, evidencia_url, motivo, estado, monto_pagado, usuario_validador_id, apoderado_pagador_id, compromiso_id) 
VALUES (1, '2027-01-25', 'url_boleta_matricula.pdf', NULL, 'VALIDADO', 500.00, 1, 4, 1);
INSERT INTO pagos (id, fecha_registro, evidencia_url, motivo, estado, monto_pagado, usuario_validador_id, apoderado_pagador_id, compromiso_id) 
VALUES (2, '2027-01-25', 'url_boleta_matricula_ana.pdf', NULL, 'VALIDADO', 500.00, 1, 4, 3);

-- Devolución para Ana
INSERT INTO devoluciones (id, fecha_devolucion, monto, constancia_url, fecha_registro, motivo, matricula_id, admin_pagador_id) 
VALUES (1, '2027-03-05', 500.00, 'url_constancia_dev.pdf', '2027-03-05', 'Retiro voluntario solicitado por el apoderado', 2, 1);

-- ============================================================================
-- 6. EVALUACIONES, NOTAS Y LIBRETAS
-- ============================================================================
-- Evaluaciones 2027
INSERT INTO evaluaciones (id, nombre, descripcion, fecha, asignacion_curso_id, bimestre_id) 
VALUES (1, 'Examen Parcial 2027', 'Evaluación de los primeros temas', '2027-03-20', 1, 1);
INSERT INTO evaluaciones (id, nombre, descripcion, fecha, asignacion_curso_id, bimestre_id) 
VALUES (2, 'Exposición Oral 2027', 'Evaluación de oratoria', '2027-03-22', 2, 1);

-- Evaluaciones 2026
INSERT INTO evaluaciones (id, nombre, descripcion, fecha, asignacion_curso_id, bimestre_id) 
VALUES (3, 'Examen Parcial 1A 2026', 'Evaluación en sección A 2026', '2026-04-15', 3, 3);
INSERT INTO evaluaciones (id, nombre, descripcion, fecha, asignacion_curso_id, bimestre_id) 
VALUES (4, 'Examen Parcial 1B 2026', 'Evaluación en sección B 2026', '2026-04-16', 4, 3);

-- Notas de Evaluación (Luis 2027)
INSERT INTO notas (id, valor, fecha_registro, estudiante_id, evaluacion_id) 
VALUES (1, 'AD', '2027-03-25', 5, 1);
INSERT INTO notas (id, valor, fecha_registro, estudiante_id, evaluacion_id) 
VALUES (2, 'A', '2027-03-26', 5, 2);

-- Notas de Competencia (Luis - Bimestre 1)
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id) 
VALUES (1, 'AD', '2027-05-10', 'Logro Destacado', 'Supera el nivel esperado', 5, 1, 1);
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id) 
VALUES (2, 'A', '2027-05-10', 'Logro Esperado', 'Logró el nivel esperado', 5, 1, 2);

-- Libreta de Luis (Generada)
INSERT INTO libretas_notas (id, fecha_generacion, estado, estudiante_id, bimestre_id, comentarios_finales_tutor) 
VALUES (1, '2027-05-12', 'GENERADA', 5, 1, 'Luis es un alumno muy aplicado, sigue así.');

-- ============================================================================
-- 7. HORARIOS, SESIONES Y ASISTENCIA
-- ============================================================================
INSERT INTO aulas (id, nombre, capacidad) VALUES (1, 'Aula 101', 30);

-- Bloque: Lunes 08:00 a 09:00 (Mate en 1A - Aula 101)
INSERT INTO bloques_horario (id, dia_semana, hora_inicio, hora_fin, aula_id, asignacion_curso_id) 
VALUES (1, 'LUNES', '08:00:00', '09:00:00', 1, 1);

-- Sesión del Lunes 01 de Marzo de 2027
INSERT INTO sesiones_clase (id, fecha, hora_inicio, hora_fin, estado, bloque_horario_id) 
VALUES (1, '2027-03-01', '2027-03-01 08:00:00', '2027-03-01 10:00:00', 'FINALIZADA', 1);

-- Asistencia del Docente (Juan - PRESENTE)
INSERT INTO asistencias_docente (id, fecha_hora_registro, estado, docente_id, sesion_clase_id) 
VALUES (1, '2027-03-01 08:00:00', 'PRESENTE', 2, 1);

-- Asistencia del Estudiante (Luis - FALTA)
INSERT INTO asistencias_estudiante (id, fecha_hora_registro, estado, sesion_clase_id, estudiante_id) 
VALUES (1, '2027-03-01 10:00:00', 'FALTA', 1, 5);

-- Reporte de Inasistencia generado por Juan hacia Luis
INSERT INTO reportes_inasistencias (id, fecha_emision, rango_inicio, rango_fin, comentario, estudiante_id, docente_emisor_id) 
VALUES (1, '2027-03-02', '2027-03-01', '2027-03-01', 'Se le notifica la falta del día lunes.', 5, 2);

-- Detalle del reporte
INSERT INTO detalles_reporte_inasistencia (id, fecha_falta, observacion, estado, asistencia_referenciada_id, reporte_inasistencia_id) 
VALUES (1, '2027-03-01', 'Sin justificación', 'FALTA', 1, 1);

-- ============================================================================
-- 8. SEGURIDAD HU-SAT-07
-- ============================================================================
INSERT INTO usuarios (id,nombre,apellido_paterno,apellido_materno,username,password_hash,dni,telefono,email,tipo_usuario,activo) VALUES
(10,'Prueba','Desactivacion','SAT07','sat07_inactivo','$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.','91000010',NULL,'sat07.inactivo@example.test','DOCENTE',TRUE),
(11,'Prueba','Restablecimiento','SAT07','sat07_clave','$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.','91000011',NULL,'sat07.clave@example.test','DOCENTE',TRUE),
(12,'Prueba','Tutor','S1S2','tutor_ficticio','$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.','91000012',NULL,'tutor.ficticio@example.test','APODERADO',TRUE),
(13,'Prueba','Alumno','S1S2','alumno_ficticio','$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.','91000013',NULL,'alumno.ficticio@example.test','ESTUDIANTE',TRUE);
INSERT INTO docentes (id) VALUES (10),(11);
INSERT INTO apoderados (id,fecha_nacimiento) VALUES (12,'1988-06-20');
INSERT INTO estudiantes (id,fecha_nacimiento,codigo,apoderado_id)
VALUES (13,'2011-02-14','EST-PRUEBA-013',12);

-- ============================================================================
-- 9. MATRÍCULA / APODERADO: caso con alumno CONFIRMADO
-- ============================================================================
INSERT INTO matriculas (id,fecha_asignacion,estado,estudiante_id,seccion_id)
VALUES (10,'2026-02-10','CONFIRMADA',13,4);

-- ============================================================================
-- 10. HORARIOS 2026 (aulas adicionales)
-- ============================================================================
INSERT INTO aulas (id,nombre,capacidad) VALUES
(10,'Aula 201 Pruebas',30),(11,'Laboratorio Pruebas',24);
INSERT INTO bloques_horario (id,dia_semana,hora_inicio,hora_fin,aula_id,asignacion_curso_id) VALUES
(10,'LUNES','08:00:00','10:00:00',10,3),
(11,'MIERCOLES','09:00:00','10:00:00',10,3),
(12,'VIERNES','10:00:00','12:00:00',10,3),
(13,'MARTES','08:00:00','09:00:00',11,4),
(14,'JUEVES','11:00:00','12:00:00',11,4);
INSERT INTO asignaciones_curso (id,curso_id,docente_id,seccion_id)
VALUES (10,2,3,3);
INSERT INTO bloques_horario (id,dia_semana,hora_inicio,hora_fin,aula_id,asignacion_curso_id)
VALUES (15,'MARTES','10:00:00','12:00:00',10,10);

-- ============================================================================
-- 11. SESIONES / ASISTENCIA
-- ============================================================================
INSERT INTO sesiones_clase(id,fecha,hora_inicio,hora_fin,estado,bloque_horario_id) VALUES
(10,'2026-11-02','2026-11-02 08:00:00','2026-11-02 10:00:00','FINALIZADA',10),
(11,'2026-11-03','2026-11-03 10:00:00','2026-11-03 12:00:00','FINALIZADA',15),
(12,'2026-11-04','2026-11-04 09:00:00','2026-11-04 10:00:00','FINALIZADA',11);
INSERT INTO asistencias_docente(id,fecha_hora_registro,estado,docente_id,sesion_clase_id) VALUES
(10,'2026-11-02 08:00:00','PRESENTE',2,10),
(11,'2026-11-03 10:15:00','TARDANZA',3,11),
(12,'2026-11-04 09:00:00','PRESENTE',2,12);
INSERT INTO asistencias_estudiante(id,fecha_hora_registro,estado,sesion_clase_id,estudiante_id) VALUES
(10,'2026-11-02 08:00:00','PRESENTE',10,5),
(11,'2026-11-02 08:00:00','FALTA',10,6),
(12,'2026-11-03 10:00:00','PRESENTE',11,6),
(13,'2026-11-04 09:05:00','TARDANZA',12,5);
INSERT INTO reportes_inasistencias(id,fecha_emision,rango_inicio,rango_fin,comentario,estudiante_id,docente_emisor_id)
VALUES (10,'2026-11-03','2026-11-02','2026-11-02','Falta ficticia de Ana para pruebas',6,2);
INSERT INTO detalles_reporte_inasistencia(id,fecha_falta,observacion,estado,asistencia_referenciada_id,reporte_inasistencia_id)
VALUES (10,'2026-11-02','Caso de prueba','FALTA',11,10);

-- ============================================================================
-- 12. EVALUACIONES 2026: notas y libretas
-- ============================================================================
INSERT INTO notas(id,valor,fecha_registro,estudiante_id,evaluacion_id) VALUES
(10,'A','2026-04-20',5,3),(11,'B','2026-04-20',6,3);
INSERT INTO notas_competencia(id,valor,fecha_registro,descripcion,conclusion_descriptiva,estudiante_id,bimestre_id,competencia_id)
VALUES
(10,'A','2026-05-12','Logro Esperado','Cumple los objetivos',5,3,1),
(11,'B','2026-05-12','En proceso','Necesita reforzar',6,3,1);
INSERT INTO libretas_notas(id,fecha_generacion,estado,estudiante_id,bimestre_id,comentarios_finales_tutor)
VALUES (10,'2026-05-16','GENERADA',5,3,'Libreta de ejemplo'),
       (11,NULL,'PENDIENTE',6,3,NULL);

-- ============================================================================
-- 13. MATRÍCULA Y PAGOS 2026
-- ============================================================================
INSERT INTO compromisos_pago(id,tipo_compromiso,mes,fecha_emision,monto_original,monto_mora,estado,matricula_id) VALUES
(10,'MATRICULA',NULL,'2026-02-01',450.00,0.00,'PAGADO',3),
(11,'PENSION','MARZO','2026-03-01',280.00,5.00,'PENDIENTE',3),
(12,'MATRICULA',NULL,'2026-02-01',450.00,0.00,'PENDIENTE',4);
INSERT INTO pagos(id,fecha_registro,evidencia_url,motivo,estado,monto_pagado,usuario_validador_id,apoderado_pagador_id,compromiso_id)
VALUES (10,'2026-02-05','evidencia-prueba.pdf',NULL,'VALIDADO',450.00,1,4,10),
       (11,'2026-03-10',NULL,'Pendiente de revision','PENDIENTE',280.00,NULL,4,11);

-- ============================================================================
-- 14. SPRINT 1: usuarios inactivos y alumnos activos para matrícula
-- ============================================================================
INSERT INTO usuarios (id,nombre,apellido_paterno,username,password_hash,dni,email,tipo_usuario,activo) VALUES
(20,'Docente','Inactivo','docente_inactivo_s1','$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.','91000020','docente.inactivo@example.test','DOCENTE',FALSE),
(21,'Alumno','Inactivo','alumno_inactivo_s1','$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.','91000021','alumno.inactivo@example.test','ESTUDIANTE',FALSE),
(22,'Alumno','PorMatricular','alumno_por_matricular','$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.','91000022','alumno.por.matricular@example.test','ESTUDIANTE',TRUE),
(23,'Alumno','PorEmitir','alumno_por_emitir','$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.','91000023','alumno.por.emitir@example.test','ESTUDIANTE',TRUE),
(24,'Alumno','PorValidar','alumno_por_validar','$2a$10$oEy6JabF4ZPnpVXF1UuU7OoWeoIG/MwhnokFRhaO/lYkPIOmhqZu.','91000024','alumno.por.validar@example.test','ESTUDIANTE',TRUE);
INSERT INTO docentes (id) VALUES (20);
INSERT INTO estudiantes (id,fecha_nacimiento,codigo,apoderado_id) VALUES
(21,'2013-01-05','EST-PRUEBA-021',12),
(22,'2013-02-06','EST-PRUEBA-022',12),
(23,'2013-03-07','EST-PRUEBA-023',12),
(24,'2013-04-08','EST-PRUEBA-024',12);

-- GEMAP-03: alumno 22 sin matrícula. GEMAP-04: matrícula 21 sin compromiso.
INSERT INTO matriculas (id,fecha_asignacion,estado,estudiante_id,seccion_id) VALUES
(20,'2026-10-15','PENDIENTE',23,2),
(21,'2026-10-15','PENDIENTE',24,2);
INSERT INTO compromisos_pago (id,tipo_compromiso,mes,fecha_emision,monto_original,monto_mora,estado,matricula_id)
VALUES (20,'MATRICULA',NULL,'2026-10-15',450.00,0.00,'PENDIENTE',21);
INSERT INTO pagos (id,fecha_registro,evidencia_url,motivo,estado,monto_pagado,usuario_validador_id,apoderado_pagador_id,compromiso_id)
VALUES (20,'2026-10-16','comprobante-ficticio-020.pdf',NULL,'PENDIENTE',450.00,NULL,12,20);

-- ============================================================================
-- 15. EVAL-02: evaluación de 1A 2026 sin notas
-- ============================================================================
INSERT INTO evaluaciones (id,nombre,descripcion,fecha,asignacion_curso_id,bimestre_id)
VALUES (20,'Práctica de Matemática 1A','Evaluación lista para registrar notas','2026-04-24',3,3);

-- ============================================================================
-- 16. SAT-06: log de error de contraste
-- ============================================================================
INSERT INTO logs_error (id,fecha_hora,usuario_id,modulo,tipo_error,mensaje,detalle,endpoint,metodo_http,codigo_estado)
VALUES (20,'2026-11-04 10:20:00',NULL,'MATRICULA','Excepción no controlada','Falla simulada de matrícula',NULL,'/api/v1/matriculas','POST',500);

COMMIT;