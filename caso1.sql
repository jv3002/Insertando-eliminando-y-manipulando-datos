
-- ===================================================
-- CASO 1 - Reportería de Asesorías (Banca sector=3 y Retail sector=4)
-- Archivo: caso1.sql
-- Usar: Ejecutar conectado como PRY2205_S6 en Oracle SQL Developer
-- Requisitos: usar UNION ALL (operador SET), subconsultas, joins, funciones de fila y de grupo,
--             alias, restricción de datos, ORDER BY, redondeo a enteros y fechas paramétricas.
-- ===================================================

SET SERVEROUTPUT ON;
-- Reporte: profesionales que trabajaron en ambos sectores: Banca (3) y Retail (4)

SELECT
  p.id_profesional                                                     AS ID_PROFESIONAL,
  p.appaterno || ' ' || p.apmaterno || ', ' || p.nombre               AS NOMBRE_COMPLETO,
  NVL(SUM(CASE WHEN tx.cod_sector = 3 THEN tx.cnt ELSE 0 END),0)       AS ASES_BANCA,
  NVL(SUM(CASE WHEN tx.cod_sector = 3 THEN tx.sumhon ELSE 0 END),0)    AS HONOR_BANCA,
  NVL(SUM(CASE WHEN tx.cod_sector = 4 THEN tx.cnt ELSE 0 END),0)       AS ASES_RETAIL,
  NVL(SUM(CASE WHEN tx.cod_sector = 4 THEN tx.sumhon ELSE 0 END),0)    AS HONOR_RETAIL,
  NVL(SUM(tx.cnt),0)                                                   AS TOTAL_ASES,
  NVL(SUM(tx.sumhon),0)                                                AS TOTAL_HONOR
FROM profesional p
LEFT JOIN (
  -- Usamos operador SET (UNION ALL) para obtener filas por id_profesional+sector
  SELECT a.id_profesional, e.cod_sector, COUNT(*) AS cnt, ROUND(SUM(a.honorario)) AS sumhon
  FROM asesoria a
  JOIN empresa e ON a.cod_empresa = e.cod_empresa
  WHERE e.cod_sector = 3
    AND a.fin_asesoria IS NOT NULL
  GROUP BY a.id_profesional, e.cod_sector

  UNION ALL

  SELECT a.id_profesional, e.cod_sector, COUNT(*) AS cnt, ROUND(SUM(a.honorario)) AS sumhon
  FROM asesoria a
  JOIN empresa e ON a.cod_empresa = e.cod_empresa
  WHERE e.cod_sector = 4
    AND a.fin_asesoria IS NOT NULL
  GROUP BY a.id_profesional, e.cod_sector
) tx ON p.id_profesional = tx.id_profesional
-- Restricción: solo profesionales que tienen asesorías en ambos sectores
WHERE EXISTS (
  SELECT 1 FROM asesoria a2 JOIN empresa e2 ON a2.cod_empresa = e2.cod_empresa
  WHERE a2.id_profesional = p.id_profesional AND e2.cod_sector = 3 AND a2.fin_asesoria IS NOT NULL
)
AND EXISTS (
  SELECT 1 FROM asesoria a3 JOIN empresa e3 ON a3.cod_empresa = e3.cod_empresa
  WHERE a3.id_profesional = p.id_profesional AND e3.cod_sector = 4 AND a3.fin_asesoria IS NOT NULL
)
GROUP BY p.id_profesional, p.appaterno, p.apmaterno, p.nombre
ORDER BY p.id_profesional;
