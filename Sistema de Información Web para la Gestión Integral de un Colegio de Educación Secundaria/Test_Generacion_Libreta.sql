use educoders;




-- ============================================================================
-- SQL COMPLEMENTARIO PARA HU-EVAL-06 - LIBRETA PARCIAL DE NOTAS
-- ============================================================================
-- Asignaciones de cursos adicionales, notas de competencias y libretas
-- para Luis (id=5) y Ana (id=6) en Bimestres I, II y III (año 2026)
-- ============================================================================

-- ============================================================================
-- 1. ASIGNAR CURSOS ADICIONALES A SECCIÓN 3 (Año 2026)
-- ============================================================================
-- Comunicación YA EXISTE (id=10 en DML v4.3)

-- Ciencias Sociales
INSERT INTO asignaciones_curso (id, curso_id, docente_id, seccion_id) VALUES (13, 3, 2, 3);

-- Ciencia y Tecnología
INSERT INTO asignaciones_curso (id, curso_id, docente_id, seccion_id) VALUES (14, 4, 2, 3);

-- Inglés
INSERT INTO asignaciones_curso (id, curso_id, docente_id, seccion_id) VALUES (15, 5, 3, 3);

-- Educación Física
INSERT INTO asignaciones_curso (id, curso_id, docente_id, seccion_id) VALUES (16, 6, 2, 3);

-- Arte y Cultura
INSERT INTO asignaciones_curso (id, curso_id, docente_id, seccion_id) VALUES (17, 7, 3, 3);

-- ============================================================================
-- 2. NOTAS DE COMPETENCIA - LUIS (id=5) - BIMESTRE I (id=3)
-- ============================================================================

-- Matemáticas (completar las faltantes, ya tiene competencia 1 y 2 en DML)
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (300, 'A', '2026-04-10', 'Logro Esperado', 'Buen razonamiento matemático', 5, 3, 3);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (301, 'B', '2026-04-11', 'En proceso', 'Necesita reforzar geometría', 5, 3, 4);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (302, 'A', '2026-04-12', 'Logro Esperado', 'Buen análisis de datos', 5, 3, 5);

-- Comunicación (ya tiene competencia 2 en DML)
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (303, 'B', '2026-04-16', 'En proceso', 'Necesita mejorar lectura', 5, 3, 6);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (304, 'A', '2026-04-17', 'Logro Esperado', 'Buena redacción', 5, 3, 7);

-- Ciencias Sociales
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (305, 'B', '2026-04-20', 'En proceso', 'Interés en historia', 5, 3, 8);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (306, 'A', '2026-04-21', 'Logro Esperado', 'Conciencia ambiental', 5, 3, 9);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (307, 'B', '2026-04-22', 'En proceso', 'Necesita reforzar economía', 5, 3, 10);

-- Ciencia y Tecnología
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (308, 'A', '2026-04-25', 'Logro Esperado', 'Buen método científico', 5, 3, 11);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (309, 'B', '2026-04-26', 'En proceso', 'Necesita reforzar física', 5, 3, 12);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (310, 'A', '2026-04-27', 'Logro Esperado', 'Creativo en proyectos', 5, 3, 13);

-- Inglés
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (311, 'B', '2026-04-28', 'En proceso', 'Necesita practicar speaking', 5, 3, 14);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (312, 'A', '2026-04-29', 'Logro Esperado', 'Buena comprensión lectora', 5, 3, 15);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (313, 'B', '2026-04-30', 'En proceso', 'Necesita mejorar escritura', 5, 3, 16);

-- Educación Física
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (314, 'A', '2026-05-01', 'Logro Esperado', 'Buena coordinación motriz', 5, 3, 17);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (315, 'A', '2026-05-02', 'Logro Esperado', 'Hábitos saludables', 5, 3, 18);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (316, 'A', '2026-05-03', 'Logro Esperado', 'Buen trabajo en equipo', 5, 3, 19);

-- Arte y Cultura
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (317, 'A', '2026-05-05', 'Logro Esperado', 'Buena apreciación artística', 5, 3, 20);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (318, 'A', '2026-05-06', 'Logro Esperado', 'Creativo en proyectos artísticos', 5, 3, 21);

-- ============================================================================
-- 3. NOTAS DE COMPETENCIA - LUIS (id=5) - BIMESTRE II (id=4)
-- ============================================================================

-- Matemáticas
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (320, 'A', '2026-06-10', 'Logro Destacado', 'Excelente en cálculo', 5, 4, 1);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (321, 'A', '2026-06-11', 'Logro Esperado', 'Buen manejo de ecuaciones', 5, 4, 3);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (322, 'B', '2026-06-12', 'En proceso', 'Necesita reforzar geometría', 5, 4, 4);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (323, 'A', '2026-06-13', 'Logro Esperado', 'Buen análisis estadístico', 5, 4, 5);

-- Comunicación
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (324, 'A', '2026-06-15', 'Logro Destacado', 'Excelente oratoria', 5, 4, 2);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (325, 'A', '2026-06-16', 'Logro Esperado', 'Mejoró comprensión lectora', 5, 4, 6);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (326, 'A', '2026-06-17', 'Logro Esperado', 'Excelente redacción', 5, 4, 7);

-- Ciencias Sociales
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (327, 'A', '2026-06-20', 'Logro Esperado', 'Buen análisis histórico', 5, 4, 8);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (328, 'A', '2026-06-21', 'Logro Esperado', 'Compromiso ambiental', 5, 4, 9);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (329, 'B', '2026-06-22', 'En proceso', 'Necesita reforzar economía', 5, 4, 10);

-- Ciencia y Tecnología
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (330, 'A', '2026-06-25', 'Logro Destacado', 'Excelente indagación', 5, 4, 11);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (331, 'A', '2026-06-26', 'Logro Esperado', 'Buen conocimiento de física', 5, 4, 12);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (332, 'A', '2026-06-27', 'Logro Esperado', 'Proyecto tecnológico innovador', 5, 4, 13);

-- Inglés
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (333, 'A', '2026-06-28', 'Logro Esperado', 'Mejoró speaking', 5, 4, 14);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (334, 'A', '2026-06-29', 'Logro Destacado', 'Excelente lectura en inglés', 5, 4, 15);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (335, 'A', '2026-06-30', 'Logro Esperado', 'Buena escritura en inglés', 5, 4, 16);

-- Educación Física
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (336, 'A', '2026-07-01', 'Logro Esperado', 'Excelente motricidad', 5, 4, 17);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (337, 'A', '2026-07-02', 'Logro Destacado', 'Hábitos muy saludables', 5, 4, 18);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (338, 'A', '2026-07-03', 'Logro Esperado', 'Líder en deportes', 5, 4, 19);

-- Arte y Cultura
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (339, 'A', '2026-07-05', 'Logro Destacado', 'Excelente apreciación artística', 5, 4, 20);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (340, 'A', '2026-07-06', 'Logro Esperado', 'Proyecto artístico destacado', 5, 4, 21);

-- ============================================================================
-- 4. NOTAS DE COMPETENCIA - ANA (id=6) - BIMESTRE I (id=3)
-- ============================================================================

-- Matemáticas (ya tiene competencia 1 en DML)
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (400, 'B', '2026-04-11', 'En proceso', 'Dificultad con ecuaciones', 6, 3, 3);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (401, 'A', '2026-04-12', 'Logro Esperado', 'Buena geometría', 6, 3, 4);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (402, 'B', '2026-04-13', 'En proceso', 'Necesita reforzar estadística', 6, 3, 5);

-- Comunicación
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (403, 'A', '2026-04-15', 'Logro Esperado', 'Buena expresión oral', 6, 3, 2);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (404, 'A', '2026-04-16', 'Logro Destacado', 'Excelente lectura', 6, 3, 6);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (405, 'B', '2026-04-17', 'En proceso', 'Necesita mejorar redacción', 6, 3, 7);

-- Ciencias Sociales
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (406, 'A', '2026-04-20', 'Logro Esperado', 'Buen conocimiento histórico', 6, 3, 8);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (407, 'A', '2026-04-21', 'Logro Esperado', 'Compromiso ambiental', 6, 3, 9);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (408, 'B', '2026-04-22', 'En proceso', 'Necesita reforzar economía', 6, 3, 10);

-- Ciencia y Tecnología
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (409, 'B', '2026-04-25', 'En proceso', 'Necesita mejorar método científico', 6, 3, 11);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (410, 'A', '2026-04-26', 'Logro Esperado', 'Buen conocimiento de física', 6, 3, 12);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (411, 'A', '2026-04-27', 'Logro Esperado', 'Creativa en proyectos', 6, 3, 13);

-- Inglés
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (412, 'A', '2026-04-28', 'Logro Esperado', 'Buena expresión oral', 6, 3, 14);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (413, 'B', '2026-04-29', 'En proceso', 'Necesita reforzar lectura', 6, 3, 15);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (414, 'B', '2026-04-30', 'En proceso', 'Necesita mejorar escritura', 6, 3, 16);

-- Educación Física
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (415, 'A', '2026-05-01', 'Logro Esperado', 'Buena coordinación', 6, 3, 17);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (416, 'A', '2026-05-02', 'Logro Esperado', 'Hábitos saludables', 6, 3, 18);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (417, 'A', '2026-05-03', 'Logro Esperado', 'Buena compañera', 6, 3, 19);

-- Arte y Cultura
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (418, 'A', '2026-05-05', 'Logro Destacado', 'Excelente apreciación artística', 6, 3, 20);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (419, 'A', '2026-05-06', 'Logro Esperado', 'Creativa en arte', 6, 3, 21);

-- ============================================================================
-- 5. NOTAS DE COMPETENCIA - ANA (id=6) - BIMESTRE II (id=4)
-- ============================================================================

-- Matemáticas
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (420, 'A', '2026-06-10', 'Logro Esperado', 'Mejoró cálculo', 6, 4, 1);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (421, 'A', '2026-06-11', 'Logro Esperado', 'Buen manejo de ecuaciones', 6, 4, 3);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (422, 'A', '2026-06-12', 'Logro Destacado', 'Excelente en geometría', 6, 4, 4);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (423, 'B', '2026-06-13', 'En proceso', 'Necesita reforzar estadística', 6, 4, 5);

-- Comunicación
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (424, 'A', '2026-06-15', 'Logro Destacado', 'Excelente oratoria', 6, 4, 2);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (425, 'A', '2026-06-16', 'Logro Destacado', 'Excelente lectura', 6, 4, 6);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (426, 'A', '2026-06-17', 'Logro Esperado', 'Mejoró redacción', 6, 4, 7);

-- Ciencias Sociales
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (427, 'A', '2026-06-20', 'Logro Destacado', 'Excelente análisis histórico', 6, 4, 8);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (428, 'A', '2026-06-21', 'Logro Destacado', 'Líder ambiental', 6, 4, 9);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (429, 'A', '2026-06-22', 'Logro Esperado', 'Buen conocimiento económico', 6, 4, 10);

-- Ciencia y Tecnología
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (430, 'A', '2026-06-25', 'Logro Esperado', 'Buena indagación', 6, 4, 11);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (431, 'A', '2026-06-26', 'Logro Destacado', 'Excelente en física', 6, 4, 12);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (432, 'A', '2026-06-27', 'Logro Esperado', 'Proyecto tecnológico creativo', 6, 4, 13);

-- Inglés
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (433, 'A', '2026-06-28', 'Logro Destacado', 'Excelente speaking', 6, 4, 14);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (434, 'A', '2026-06-29', 'Logro Esperado', 'Mejoró lectura', 6, 4, 15);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (435, 'A', '2026-06-30', 'Logro Esperado', 'Buena escritura en inglés', 6, 4, 16);

-- Educación Física
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (436, 'A', '2026-07-01', 'Logro Destacado', 'Excelente motricidad', 6, 4, 17);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (437, 'A', '2026-07-02', 'Logro Destacado', 'Hábitos muy saludables', 6, 4, 18);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (438, 'A', '2026-07-03', 'Logro Esperado', 'Líder en deportes', 6, 4, 19);

-- Arte y Cultura
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (439, 'A', '2026-07-05', 'Logro Destacado', 'Excelente apreciación artística', 6, 4, 20);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (440, 'A', '2026-07-06', 'Logro Destacado', 'Proyecto artístico destacado', 6, 4, 21);

-- ============================================================================
-- 6. LIBRETAS GENERADAS - LUIS (id=5) - BIM_1 y BIM_2
-- ============================================================================

INSERT INTO libretas_notas (id, fecha_generacion, estado, estudiante_id, bimestre_id, comentarios_finales_tutor)
VALUES (51, '2026-08-05', 'GENERADA', 5, 4, 'Luis ha mejorado significativamente en el segundo bimestre. Excelente progreso en Inglés y Ciencias. Sigue así.');

-- ============================================================================
-- 7. LIBRETAS GENERADAS - ANA (id=6) - BIM_1 y BIM_2
-- ============================================================================


INSERT INTO libretas_notas (id, fecha_generacion, estado, estudiante_id, bimestre_id, comentarios_finales_tutor)
VALUES (53, '2026-08-06', 'GENERADA', 6, 4, 'Ana ha superado las dificultades iniciales en Matemáticas. Destacado desempeño en Arte y Educación Física. Excelente actitud hacia el aprendizaje.');

-- ============================================================================
-- 8. NOTAS PARCIALES - LUIS (id=5) - BIMESTRE III (id=5)
-- Solo algunas competencias por curso (al menos 1 por curso para permitir generación)
-- ============================================================================

-- Matemáticas: solo 2 de 4 competencias
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (500, 'A', '2026-10-10', 'Logro Esperado', 'Buen cálculo numérico', 5, 5, 1);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (501, 'B', '2026-10-11', 'En proceso', 'Necesita reforzar ecuaciones', 5, 5, 3);

-- Comunicación: solo 1 de 3 competencias
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (502, 'A', '2026-10-12', 'Logro Esperado', 'Buena expresión oral', 5, 5, 2);

-- Ciencias Sociales: solo 2 de 3 competencias
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (503, 'A', '2026-10-13', 'Logro Esperado', 'Buen análisis histórico', 5, 5, 8);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (504, 'B', '2026-10-14', 'En proceso', 'Necesita reforzar economía', 5, 5, 10);

-- Ciencia y Tecnología: solo 1 de 3 competencias
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (505, 'A', '2026-10-15', 'Logro Esperado', 'Buen método científico', 5, 5, 11);

-- Inglés: solo 2 de 3 competencias
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (506, 'A', '2026-10-16', 'Logro Esperado', 'Buena expresión oral', 5, 5, 14);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (507, 'B', '2026-10-17', 'En proceso', 'Necesita mejorar escritura', 5, 5, 16);

-- Educación Física: solo 1 de 3 competencias
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (508, 'A', '2026-10-18', 'Logro Esperado', 'Buena coordinación motriz', 5, 5, 17);

-- Arte y Cultura: solo 1 de 2 competencias
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (509, 'A', '2026-10-19', 'Logro Destacado', 'Excelente apreciación artística', 5, 5, 20);

-- ============================================================================
-- 9. NOTAS PARCIALES - ANA (id=6) - BIMESTRE III (id=5)
-- Solo algunas competencias por curso (al menos 1 por curso para permitir generación)
-- ============================================================================

-- Matemáticas: solo 2 de 4 competencias
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (510, 'B', '2026-10-10', 'En proceso', 'Necesita reforzar cálculo', 6, 5, 3);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (511, 'A', '2026-10-11', 'Logro Esperado', 'Buena geometría', 6, 5, 4);

-- Comunicación: solo 1 de 3 competencias
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (512, 'A', '2026-10-12', 'Logro Destacado', 'Excelente lectura', 6, 5, 6);

-- Ciencias Sociales: solo 2 de 3 competencias
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (513, 'A', '2026-10-13', 'Logro Destacado', 'Excelente análisis histórico', 6, 5, 8);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (514, 'A', '2026-10-14', 'Logro Esperado', 'Compromiso ambiental', 6, 5, 9);

-- Ciencia y Tecnología: solo 1 de 3 competencias
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (515, 'A', '2026-10-15', 'Logro Esperado', 'Buena indagación', 6, 5, 11);

-- Inglés: solo 2 de 3 competencias
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (516, 'A', '2026-10-16', 'Logro Destacado', 'Excelente speaking', 6, 5, 14);

INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (517, 'B', '2026-10-17', 'En proceso', 'Necesita reforzar lectura', 6, 5, 15);

-- Educación Física: solo 1 de 3 competencias
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (518, 'A', '2026-10-18', 'Logro Destacado', 'Excelente motricidad', 6, 5, 17);

-- Arte y Cultura: solo 1 de 2 competencias
INSERT INTO notas_competencia (id, valor, fecha_registro, descripcion, conclusion_descriptiva, estudiante_id, bimestre_id, competencia_id)
VALUES (519, 'A', '2026-10-19', 'Logro Destacado', 'Excelente creatividad artística', 6, 5, 21);