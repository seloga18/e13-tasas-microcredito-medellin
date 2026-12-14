-- Periodo (S8, paso 2): cuántos meses y cortes semanales tiene cada año en el hecho.
-- Espero: 2025 con 12 meses; 2026 de enero a agosto (8 meses, último corte 2026-08-28).
SELECT
  EXTRACT(YEAR FROM fecha_corte) AS anio,
  COUNT(DISTINCT EXTRACT(MONTH FROM fecha_corte)) AS meses,
  COUNT(DISTINCT fecha_corte) AS cortes_semanales,
  MIN(fecha_corte) AS primer_corte,
  MAX(fecha_corte) AS ultimo_corte,
  COUNT(*) AS filas
FROM mart.fct_desembolsos
GROUP BY anio
ORDER BY anio;
