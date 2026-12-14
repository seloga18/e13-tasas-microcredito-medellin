-- Hallazgo 2: la tasa ponderada del mercado (todas las entidades) en los mismos meses de dos años:
--   enero–agosto de 2025 frente a enero–agosto de 2026. Se comparan meses iguales porque 2026
--   solo llega hasta el corte del 2026-08-28 (un año incompleto no se compara con uno completo).
WITH anual AS (
  SELECT
    EXTRACT(YEAR FROM fecha_corte) AS anio,
    COUNT(DISTINCT EXTRACT(MONTH FROM fecha_corte)) AS meses,
    SUM(montos_desembolsados) AS monto,
    SUM(tasa_efectiva_promedio * montos_desembolsados) / SUM(montos_desembolsados) AS tasa
  FROM mart.fct_desembolsos
  WHERE EXTRACT(MONTH FROM fecha_corte) <= 8
    AND tasa_efectiva_promedio IS NOT NULL AND montos_desembolsados IS NOT NULL
  GROUP BY anio
),
par AS (
  SELECT
    MAX(IF(anio = 2025, tasa, NULL)) AS antes,
    MAX(IF(anio = 2026, tasa, NULL)) AS despues,
    MAX(IF(anio = 2025, meses, NULL)) AS meses_antes,
    MAX(IF(anio = 2026, meses, NULL)) AS meses_despues,
    MAX(IF(anio = 2025, monto, NULL)) AS monto_antes,
    MAX(IF(anio = 2026, monto, NULL)) AS monto_despues
  FROM anual
)
SELECT
  meses_antes, meses_despues,
  ROUND(antes, 2) AS tasa_2025, ROUND(despues, 2) AS tasa_2026,
  ROUND(despues - antes, 2) AS cambio_puntos,
  ROUND(100 * (despues / antes - 1), 1) AS cambio_pct,
  ROUND(monto_antes / 1e9, 1) AS monto_2025_miles_de_millones,
  ROUND(monto_despues / 1e9, 1) AS monto_2026_miles_de_millones
FROM par;
