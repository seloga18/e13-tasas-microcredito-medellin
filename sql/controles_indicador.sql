-- Controles del indicador 1 (misma CTE de sql/indicador_1.sql).
-- Espero: 01 = 54376 · 02 = 03 = 54376 · 04 = 23880 filas que entran (15 entidades)
--         05 = 211 filas de 2026 que no entran porque su tasa quedó nula (T3).
WITH una_por_llave AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY codigo_entidad, fecha_corte, tipo_de_persona, sexo, grupo_etnico, tipo_de_garantia, producto_de_credito, plazo_de_credito, antiguedad_de_la_empresa, tipo_de_tasa, rango_monto_desembolsado, clase_deudor, codigo_ciiu
      ORDER BY id_fila) AS n_copia
  FROM staging.stg_w9zh_vetq
)
SELECT '01 filas en el staging' AS control, COUNT(*) AS valor FROM una_por_llave
UNION ALL SELECT '02 llaves distintas',
  COUNT(DISTINCT FORMAT('%t', (codigo_entidad, fecha_corte, tipo_de_persona, sexo, grupo_etnico, tipo_de_garantia, producto_de_credito, plazo_de_credito, antiguedad_de_la_empresa, tipo_de_tasa, rango_monto_desembolsado, clase_deudor, codigo_ciiu))) FROM una_por_llave
UNION ALL SELECT '03 filas con n_copia = 1', COUNTIF(n_copia = 1) FROM una_por_llave
UNION ALL SELECT '04 filas que entran al indicador',
  COUNTIF(n_copia = 1 AND EXTRACT(YEAR FROM fecha_corte) = 2026
          AND tasa_efectiva_promedio IS NOT NULL AND montos_desembolsados IS NOT NULL) FROM una_por_llave
UNION ALL SELECT '05 filas de 2026 que no entran por tasa nula',
  COUNTIF(n_copia = 1 AND EXTRACT(YEAR FROM fecha_corte) = 2026 AND tasa_efectiva_promedio IS NULL) FROM una_por_llave
ORDER BY control;
