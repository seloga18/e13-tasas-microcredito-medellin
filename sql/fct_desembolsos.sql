-- Hecho desembolsos. Granularidad: una fila = lo que una entidad desembolsó en crédito productivo
--   a microempresas de Medellín en una semana (fecha_corte), para una combinación de tipo de persona,
--   sexo, grupo étnico, garantía, producto, plazo, antigüedad de la empresa, tipo de tasa, rango de monto,
--   clase de deudor y CIIU.
-- Llave natural (13 columnas): codigo_entidad, fecha_corte, tipo_de_persona, sexo, grupo_etnico, tipo_de_garantia, producto_de_credito, plazo_de_credito, antiguedad_de_la_empresa, tipo_de_tasa, rango_monto_desembolsado, clase_deudor, codigo_ciiu.
-- H1 Una fila por llave. No hay criterio de negocio para escoger (en la fuente no hay copias):
--    si alguna vez se repite, se queda la de menor id_fila y filas_en_staging lo muestra.
-- H2 mes = primer día del mes de fecha_corte, para agrupar los indicadores por mes.
CREATE OR REPLACE TABLE mart.fct_desembolsos AS
WITH numeradas AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY codigo_entidad, fecha_corte, tipo_de_persona, sexo, grupo_etnico, tipo_de_garantia, producto_de_credito, plazo_de_credito, antiguedad_de_la_empresa, tipo_de_tasa, rango_monto_desembolsado, clase_deudor, codigo_ciiu
      ORDER BY id_fila) AS n_copia,
    COUNT(*) OVER (PARTITION BY codigo_entidad, fecha_corte, tipo_de_persona, sexo, grupo_etnico, tipo_de_garantia, producto_de_credito, plazo_de_credito, antiguedad_de_la_empresa, tipo_de_tasa, rango_monto_desembolsado, clase_deudor, codigo_ciiu) AS filas_llave
  FROM staging.stg_w9zh_vetq
)
SELECT
  codigo_entidad, fecha_corte, tipo_de_persona, sexo, grupo_etnico, tipo_de_garantia, producto_de_credito, plazo_de_credito, antiguedad_de_la_empresa, tipo_de_tasa, rango_monto_desembolsado, clase_deudor, codigo_ciiu,
  tipo_entidad,                                          -- para cruzar con mart.dim_entidad (S7)
  nombre_entidad,
  DATE_TRUNC(fecha_corte, MONTH) AS mes,                 -- H2
  tasa_efectiva_promedio,
  montos_desembolsados,
  numero_de_creditos,
  filas_llave AS filas_en_staging,
  id_fila,
  archivo_origen
FROM numeradas
WHERE n_copia = 1;                                       -- H1
