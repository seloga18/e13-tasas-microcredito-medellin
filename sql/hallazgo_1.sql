-- Hallazgo 1: en enero–agosto de 2026, ¿a qué tasa prestan las dos entidades que más desembolsan
--   crédito productivo a microempresas de Medellín, frente a las demás?
-- Tasa efectiva anual ponderada por monto. Población: créditos productivos desembolsados (no los negados).
WITH base AS (
  SELECT nombre_entidad, tasa_efectiva_promedio AS tasa, montos_desembolsados AS monto
  FROM mart.fct_desembolsos
  WHERE EXTRACT(YEAR FROM fecha_corte) = 2026
    AND tasa_efectiva_promedio IS NOT NULL AND montos_desembolsados IS NOT NULL
),
por_entidad AS (
  SELECT nombre_entidad, SUM(monto) AS monto
  FROM base
  GROUP BY nombre_entidad
),
top2 AS (
  SELECT nombre_entidad
  FROM por_entidad
  ORDER BY monto DESC
  LIMIT 2
),
grupos AS (
  SELECT
    IF(b.nombre_entidad IN (SELECT nombre_entidad FROM top2), 'Las 2 que más prestan', 'Las demás') AS grupo,
    b.*
  FROM base AS b
)
SELECT
  grupo,
  STRING_AGG(DISTINCT nombre_entidad, ', ' ORDER BY nombre_entidad) AS entidades,
  COUNT(*) AS filas,
  ROUND(SUM(monto) / 1e9, 1) AS monto_miles_de_millones,
  ROUND(100 * SUM(monto) / SUM(SUM(monto)) OVER (), 1) AS pct_del_monto,
  ROUND(SUM(tasa * monto) / SUM(monto), 2) AS tasa_ponderada
FROM grupos
GROUP BY grupo
ORDER BY grupo DESC;
