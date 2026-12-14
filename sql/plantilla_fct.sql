-- Hecho TU_HECHO. Granularidad: una fila = … (escríbela con palabras).
-- Llave natural: columna1, columna2, columna3 (las que identifican un hecho del mundo real).
-- H1 Una fila por llave. Orden: columna_criterio (y el desempate: id_fila).
-- Cambia TU_HECHO, TU_TABLA, las columnas y la medida por los tuyos.
CREATE OR REPLACE TABLE mart.fct_TU_HECHO AS
WITH numeradas AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY columna1, columna2, columna3
      ORDER BY columna_criterio DESC, id_fila) AS n_copia,
    COUNT(*) OVER (PARTITION BY columna1, columna2, columna3) AS filas_llave
  FROM staging.stg_TU_TABLA
)
SELECT
  columna1,
  columna2,
  columna3,
  medida1,
  filas_llave AS filas_en_staging,
  id_fila
FROM numeradas
WHERE n_copia = 1;
