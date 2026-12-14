-- Indicador 1 desde el mart (S7, paso 9): el hecho unido con la dimensión entidad.
-- Tiene que dar lo mismo que sql/indicador_1.sql, entidad por entidad, y ahora trae el tipo de entidad.
SELECT
  d.nombre_tipo_entidad,
  d.nombre_entidad,
  COUNT(*) AS filas_que_entran,
  CAST(ROUND(SUM(f.montos_desembolsados)) AS INT64) AS monto_desembolsado,
  ROUND(SUM(f.tasa_efectiva_promedio * f.montos_desembolsados) / SUM(f.montos_desembolsados), 2) AS tasa_ponderada
FROM mart.fct_desembolsos AS f
JOIN mart.dim_entidad AS d
  ON d.tipo_entidad = f.tipo_entidad AND d.codigo_entidad = f.codigo_entidad
WHERE EXTRACT(YEAR FROM f.fecha_corte) = 2026
  AND f.tasa_efectiva_promedio IS NOT NULL
  AND f.montos_desembolsados IS NOT NULL
GROUP BY d.nombre_tipo_entidad, d.nombre_entidad
ORDER BY tasa_ponderada;
