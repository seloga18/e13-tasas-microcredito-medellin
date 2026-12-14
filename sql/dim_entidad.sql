-- Dimensión entidad: una fila por entidad financiera. Clave: tipo_entidad + codigo_entidad.
-- Regla de la clave: el código de la Superfinanciera se repite entre tipos de entidad
--   (un banco y una cooperativa pueden tener el mismo número), por eso la clave lleva los dos.
-- Si una clave llega con dos nombres (por ejemplo, la entidad cambió de razón social),
--   se queda el nombre del corte más reciente; desempate: id_fila.
CREATE OR REPLACE TABLE mart.dim_entidad AS
WITH nombres AS (
  SELECT
    tipo_entidad,
    codigo_entidad,
    nombre_entidad,
    nombre_tipo_entidad,
    ROW_NUMBER() OVER (
      PARTITION BY tipo_entidad, codigo_entidad
      ORDER BY fecha_corte DESC, id_fila) AS n
  FROM staging.stg_w9zh_vetq
)
SELECT
  tipo_entidad,
  codigo_entidad,
  nombre_entidad,
  nombre_tipo_entidad
FROM nombres
WHERE n = 1;
