
-- ===================================================
-- CASO 3 - Modificación de Sueldos según actividad en marzo del año pasado
-- Archivo: caso3.sql
-- Usar: Ejecutar conectado como PRY2205_S6 en Oracle SQL Developer
-- Requisitos: reportes ANTES y DESPUÉS, DML (UPDATE/MERGE), funciones de fila y de grupo, joins, fechas paramétricas
-- ===================================================

SET SERVEROUTPUT ON;

-- Fechas paramétricas para marzo del año pasado:
-- start_march = ADD_MONTHS(TRUNC(SYSDATE,'YYYY'), -10)  -> 1-mar del año anterior
-- end_march_exclusive = ADD_MONTHS(start_march, 1)

PROMPT '--- REPORTE ANTES DE LA MODIFICACION ---';
SELECT
  p.id_profesional,
  p.appaterno || ' ' || p.apmaterno || ', ' || p.nombre         AS NOMBRE_COMPLETO,
  NVL(ROUND(SUM(a.honorario)),0)                                  AS TOTAL_HONOR_MARZO,
  NVL(ROUND(p.sueldo),0)                                           AS SUELDO_ACTUAL
FROM profesional p
LEFT JOIN asesoria a
  ON a.id_profesional = p.id_profesional
  AND a.fin_asesoria >= ADD_MONTHS(TRUNC(SYSDATE,'YYYY'), -10)
  AND a.fin_asesoria <  ADD_MONTHS(ADD_MONTHS(TRUNC(SYSDATE,'YYYY'), -10), 1)
GROUP BY p.id_profesional, p.appaterno, p.apmaterno, p.nombre, p.sueldo
HAVING NVL(SUM(a.honorario),0) > 0
ORDER BY p.id_profesional;

-- Actualizamos sueldos: +10% si total < 1.000.000, +15% si total >= 1.000.000
MERGE INTO profesional p
USING (
  SELECT a.id_profesional,
         ROUND(SUM(a.honorario)) AS total_honor
  FROM asesoria a
  WHERE a.fin_asesoria >= ADD_MONTHS(TRUNC(SYSDATE,'YYYY'), -10)
    AND a.fin_asesoria <  ADD_MONTHS(ADD_MONTHS(TRUNC(SYSDATE,'YYYY'), -10), 1)
  GROUP BY a.id_profesional
) t
ON (p.id_profesional = t.id_profesional)
WHEN MATCHED THEN
  UPDATE SET p.sueldo = ROUND(
    p.sueldo *
    CASE
      WHEN t.total_honor < 1000000 THEN 1.10
      ELSE 1.15
    END
  );

COMMIT;

PROMPT '--- REPORTE DESPUES DE LA MODIFICACION ---';
SELECT
  p.id_profesional,
  p.appaterno || ' ' || p.apmaterno || ', ' || p.nombre         AS NOMBRE_COMPLETO,
  NVL(ROUND(SUM(a.honorario)),0)                                  AS TOTAL_HONOR_MARZO,
  NVL(ROUND(p.sueldo),0)                                           AS SUELDO_NUEVO
FROM profesional p
LEFT JOIN asesoria a
  ON a.id_profesional = p.id_profesional
  AND a.fin_asesoria >= ADD_MONTHS(TRUNC(SYSDATE,'YYYY'), -10)
  AND a.fin_asesoria <  ADD_MONTHS(ADD_MONTHS(TRUNC(SYSDATE,'YYYY'), -10), 1)
GROUP BY p.id_profesional, p.appaterno, p.apmaterno, p.nombre, p.sueldo
HAVING NVL(SUM(a.honorario),0) > 0
ORDER BY p.id_profesional;
