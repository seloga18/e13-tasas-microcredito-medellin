-- Indicador 1 desde el hecho (S6, paso 8): sin CTE, porque mart.fct_desembolsos ya tiene una fila por llave.
-- Tiene que dar lo mismo que sql/indicador_1.sql, entidad por entidad.
SELECT
  nombre_entidad,
  COUNT(*) AS filas_que_entran,
  CAST(ROUND(SUM(montos_desembolsados)) AS INT64) AS monto_desembolsado,
  ROUND(SUM(tasa_efectiva_promedio * montos_desembolsados) / SUM(montos_desembolsados), 2) AS tasa_ponderada
FROM mart.fct_desembolsos
WHERE EXTRACT(YEAR FROM fecha_corte) = 2026
  AND tasa_efectiva_promedio IS NOT NULL
  AND montos_desembolsados IS NOT NULL
GROUP BY nombre_entidad
ORDER BY tasa_ponderada;
