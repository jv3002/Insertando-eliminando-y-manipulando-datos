
-- ===================================================
-- CASO 2 - Resumen de Honorarios y creación de REPORTE_MES
-- Archivo: caso2.sql
-- Usar: Ejecutar conectado como PRY2205_S6 en Oracle SQL Developer
-- Requisitos: DDL para crear tabla REPORTE_MES, funciones de fila, joins, grupos, orden, fechas paramétricas,
--             redondeo a enteros, alias.
-- ===================================================

SET SERVEROUTPUT ON;

-- Eliminamos tabla si existe (permite regenerar el reporte)
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE REPORTE_MES';
EXCEPTION WHEN OTHERS THEN
  IF SQLCODE != -942 THEN RAISE; -- -942 = tabla inexistente
END;
/

-- Calculamos dinámicamente el rango: abril del año pasado
-- Obtener 1-abril del año pasado:
-- TRUNC(SYSDATE,'YYYY') = 1-ene del año actual
-- ADD_MONTHS(..., -9) => 1-abr del año anterior
-- Rango: [start_apr, start_apr + 1 month)
CREATE TABLE REPORTE_MES AS
SELECT
  p.id_profesional                                                    AS ID_PROFESIONAL,
  p.appaterno || ' ' || p.apmaterno || ', ' || p.nombre               AS NOMBRE_COMPLETO,
  pr.nombre_profesion                                                  AS PROFESION,
  com.nom_comuna                                                       AS COMUNA,
  NVL(COUNT(a.id_profesional),0)                                        AS NRO_ASESORIAS,
  NVL(ROUND(SUM(a.honorario)),0)                                        AS MONTO_TOTAL_HONORARIOS,
  NVL(ROUND(AVG(a.honorario)),0)                                        AS HONORARIO_PROMEDIO,
  NVL(ROUND(MIN(a.honorario)),0)                                        AS HONORARIO_MIN,
  NVL(ROUND(MAX(a.honorario)),0)                                        AS HONORARIO_MAX
FROM profesional p
JOIN profesion pr ON p.cod_profesion = pr.cod_profesion
LEFT JOIN comuna com ON p.cod_comuna = com.cod_comuna
LEFT JOIN asesoria a
  ON a.id_profesional = p.id_profesional
  AND a.fin_asesoria >= ADD_MONTHS(TRUNC(SYSDATE,'YYYY'), -9)
  AND a.fin_asesoria <  ADD_MONTHS(ADD_MONTHS(TRUNC(SYSDATE,'YYYY'), -9), 1)
WHERE a.fin_asesoria IS NOT NULL
GROUP BY p.id_profesional, p.appaterno, p.apmaterno, p.nombre, pr.nombre_profesion, com.nom_comuna
HAVING COUNT(a.id_profesional) > 0
ORDER BY p.id_profesional;
