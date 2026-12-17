-- Uso: elige el año y el estado, y ejecuta.
USE educoders;
SET @anio_id = 2;                 -- 1 = 2027, 2 = 2026 (según inserts)
SET @modo = 'vigente';            -- 'anterior' | 'vigente' | 'posterior'

-- Asegura que exista el periodo
INSERT INTO periodos_matricula (fecha_inicio, fecha_fin, anio_academico_id)
SELECT CURDATE(), CURDATE(), @anio_id
WHERE NOT EXISTS (
    SELECT 1 FROM periodos_matricula WHERE anio_academico_id = @anio_id
);

-- Aplica el estado
UPDATE periodos_matricula
SET fecha_inicio = CASE @modo
        WHEN 'anterior'  THEN DATE_SUB(CURDATE(), INTERVAL 60 DAY)
        WHEN 'vigente'   THEN DATE_SUB(CURDATE(), INTERVAL 15 DAY)
        WHEN 'posterior' THEN DATE_ADD(CURDATE(), INTERVAL 15 DAY)
    END,
    fecha_fin = CASE @modo
        WHEN 'anterior'  THEN DATE_SUB(CURDATE(), INTERVAL 1 DAY)
        WHEN 'vigente'   THEN DATE_ADD(CURDATE(), INTERVAL 30 DAY)
        WHEN 'posterior' THEN DATE_ADD(CURDATE(), INTERVAL 45 DAY)
    END
WHERE anio_academico_id = @anio_id;

-- OPCIONAL: para probar pensión ("año vigente"), ajusta el año académico:
-- UPDATE anios_academicos
-- SET fecha_inicio = DATE_SUB(CURDATE(), INTERVAL 30 DAY),
--     fecha_fin = DATE_ADD(CURDATE(), INTERVAL 120 DAY)
-- WHERE id = @anio_id;