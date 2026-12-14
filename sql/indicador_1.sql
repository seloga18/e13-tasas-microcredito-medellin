-- Indicador 1: tasa efectiva anual promedio ponderada por monto desembolsado, por entidad,
--   en crédito productivo a microempresas de Medellín, enero a agosto de 2026.
--   Ponderada = SUM(tasa × monto) / SUM(monto): un crédito grande pesa más que uno pequeño.
-- Una fila del staging = lo que una entidad desembolsó en una semana para una combinación de categorías.
-- Llave (13 columnas): codigo_entidad, fecha_corte, tipo_de_persona, sexo, grupo_etnico, tipo_de_garantia, producto_de_credito, plazo_de_credito, antiguedad_de_la_empresa, tipo_de_tasa, rango_monto_desembolsado, clase_deudor, codigo_ciiu.
-- H1 Una fila por llave: si la llave se repite, se queda la de menor id_fila.
-- Entran: n_copia = 1, año 2026, tasa no nula (las 211 tasas en 0 quedaron nulas por T3) y monto no nulo.
WITH una_por_llave AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY codigo_entidad, fecha_corte, tipo_de_persona, sexo, grupo_etnico, tipo_de_garantia, producto_de_credito, plazo_de_credito, antiguedad_de_la_empresa, tipo_de_tasa, rango_monto_desembolsado, clase_deudor, codigo_ciiu
      ORDER BY id_fila) AS n_copia
  FROM staging.stg_w9zh_vetq
)
SELECT
  nombre_entidad,
  COUNT(*) AS filas_que_entran,
  CAST(ROUND(SUM(montos_desembolsados)) AS INT64) AS monto_desembolsado,
  ROUND(SUM(tasa_efectiva_promedio * montos_desembolsados) / SUM(montos_desembolsados), 2) AS tasa_ponderada
FROM una_por_llave
WHERE n_copia = 1
  AND EXTRACT(YEAR FROM fecha_corte) = 2026
  AND tasa_efectiva_promedio IS NOT NULL
  AND montos_desembolsados IS NOT NULL
GROUP BY nombre_entidad
ORDER BY tasa_ponderada;
