-- Indicador 1: … (con palabras).
-- Una fila = … · Llave: columna1, columna2, columna3.
-- H1 Una fila por llave: si la llave se repite, se queda … (id_fila).
-- Cambia TU_TABLA, las columnas, la medida, los filtros y el grupo por los tuyos.
WITH una_por_llave AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY columna1, columna2, columna3
      ORDER BY id_fila) AS n_copia
  FROM staging.stg_TU_TABLA
)
SELECT grupo, COUNT(*) AS filas_que_entran, ROUND(SUM(medida1)) AS indicador
FROM una_por_llave
WHERE n_copia = 1
  AND filtro1 = '…'
GROUP BY grupo
ORDER BY grupo;
