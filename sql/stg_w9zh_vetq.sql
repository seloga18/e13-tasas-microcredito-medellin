-- Staging de w9zh_vetq
-- Origen: bruto.w9zh_vetq, cargado tal como llegó de la API (todo es texto).
-- Fuente: Superfinanciera · Tasas de interés activas por tipo de crédito (histórico)
-- Filtro de la extracción: Medellín (05001) · Microempresa · Crédito productivo · fecha_corte desde 2025-01-01
--
-- T1 Tasa, margen y monto desembolsado pasan de texto a número decimal (NUMERIC);
--    el número de créditos pasa a entero (INT64). Antes "47.47" → después 47.47.
-- T2 La fecha de corte pasa de texto con hora a fecha: todas las horas son 00:00.
--    Antes "2026-08-28T00:00:00.000" → después 2026-08-28.
-- T3 Una tasa efectiva de 0.0 no es una tasa real para crédito productivo: queda nula
--    («no sé»), para que no baje el promedio. Antes 0.0 (211 filas, todas de Bold C.F.) → después nulo.
-- Renombres (no cambian el dato): las columnas que la API trae sin tildes ni ñ
--    (tama_o_de_empresa, tipo_de_cr_dito, ...) quedan con un nombre legible.
-- No pasan al staging: socrata_creado, socrata_actualizado, socrata_version
--    (son metadatos de la plataforma datos.gov.co, no del crédito).
-- sexo y grupo_etnico sí pasan: son parte de la llave (sin ellas, la llave se repite),
--    pero el proyecto no los analiza.
-- El staging no quita filas.
CREATE OR REPLACE VIEW staging.stg_w9zh_vetq AS
SELECT
  socrata_id AS id_fila,
  SAFE_CAST(SUBSTR(fecha_corte, 1, 10) AS DATE) AS fecha_corte,                 -- T2
  tipo_entidad,
  nombre_tipo_entidad,
  codigo_entidad,
  nombre_entidad,
  tipo_de_persona,
  sexo,
  tama_o_de_empresa AS tamano_de_empresa,
  tipo_de_cr_dito AS tipo_de_credito,
  tipo_de_garant_a AS tipo_de_garantia,
  producto_de_cr_dito AS producto_de_credito,
  plazo_de_cr_dito AS plazo_de_credito,
  NULLIF(SAFE_CAST(tasa_efectiva_promedio AS NUMERIC), 0) AS tasa_efectiva_promedio,  -- T1, T3
  SAFE_CAST(margen_adicional_a_la AS NUMERIC) AS margen_adicional,             -- T1
  SAFE_CAST(montos_desembolsados AS NUMERIC) AS montos_desembolsados,          -- T1
  SAFE_CAST(numero_de_creditos AS INT64) AS numero_de_creditos,                -- T1
  grupo_etnico,
  antiguedad_de_la_empresa,
  tipo_de_tasa,
  rango_monto_desembolsado,
  clase_deudor,
  codigo_ciiu,
  codigo_municipio,
  archivo_origen
FROM bruto.w9zh_vetq;
