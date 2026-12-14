-- Controles del indicador 1: el 02 y el 03 tienen que dar lo mismo; el 04, grupos × filas por grupo.
WITH una_por_llave AS (
  -- la misma CTE de sql/indicador_1.sql
  SELECT *, ROW_NUMBER() OVER (PARTITION BY columna1, columna2, columna3 ORDER BY id_fila) AS n_copia
  FROM staging.stg_TU_TABLA
)
SELECT '01 filas en el staging' AS control, COUNT(*) AS valor FROM una_por_llave
UNION ALL SELECT '02 llaves distintas',
  COUNT(DISTINCT FORMAT('%t', (columna1, columna2, columna3))) FROM una_por_llave
UNION ALL SELECT '03 filas con n_copia = 1', COUNTIF(n_copia = 1) FROM una_por_llave
UNION ALL SELECT '04 filas que entran al indicador',
  COUNTIF(n_copia = 1 AND filtro1 = '…') FROM una_por_llave
ORDER BY control;
