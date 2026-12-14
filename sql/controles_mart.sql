-- Cifras de control del mart (S7): el JOIN del hecho con la dimensión no infla.
-- Espero: 01 = 04 (54376) · 02 = 0 · 03 = 0 · 05 = 06 (monto total) · 07 = 15 entidades.
WITH unido AS (
  SELECT f.montos_desembolsados, d.codigo_entidad AS clave_dim
  FROM mart.fct_desembolsos AS f
  LEFT JOIN mart.dim_entidad AS d
    ON d.tipo_entidad = f.tipo_entidad AND d.codigo_entidad = f.codigo_entidad
)
SELECT '01 filas en el hecho' AS control, COUNT(*) AS valor FROM mart.fct_desembolsos
UNION ALL SELECT '02 claves repetidas en la dimension',
  COUNT(*) - COUNT(DISTINCT FORMAT('%t', (tipo_entidad, codigo_entidad))) FROM mart.dim_entidad
UNION ALL SELECT '03 filas del hecho sin dimension', COUNTIF(clave_dim IS NULL) FROM unido
UNION ALL SELECT '04 filas despues del JOIN', COUNT(*) FROM unido
UNION ALL SELECT '05 monto antes del JOIN', CAST(ROUND(SUM(montos_desembolsados)) AS INT64) FROM mart.fct_desembolsos
UNION ALL SELECT '06 monto despues del JOIN', CAST(ROUND(SUM(montos_desembolsados)) AS INT64) FROM unido
UNION ALL SELECT '07 filas de la dimension', COUNT(*) FROM mart.dim_entidad
ORDER BY control;
