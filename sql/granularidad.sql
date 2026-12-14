-- Granularidad (S6, paso 2): ¿cuántas filas, cuántas llaves y cuántas versiones distintas?
-- Una fila del staging = lo que una entidad desembolsó en crédito productivo a microempresas de Medellín
--   en una semana, para una misma combinación de categorías.
-- Llave (13 columnas): codigo_entidad, fecha_corte, tipo_de_persona, sexo, grupo_etnico, tipo_de_garantia, producto_de_credito, plazo_de_credito, antiguedad_de_la_empresa, tipo_de_tasa, rango_monto_desembolsado, clase_deudor, codigo_ciiu.
-- Medidas: tasa_efectiva_promedio, montos_desembolsados, numero_de_creditos.
-- Espero: filas = llaves = llaves_con_sus_valores = 54376 (en la API la llave no se repite).
SELECT
  COUNT(*) AS filas,
  COUNT(DISTINCT FORMAT('%t', (codigo_entidad, fecha_corte, tipo_de_persona, sexo, grupo_etnico, tipo_de_garantia, producto_de_credito, plazo_de_credito, antiguedad_de_la_empresa, tipo_de_tasa, rango_monto_desembolsado, clase_deudor, codigo_ciiu))) AS llaves,
  COUNT(DISTINCT FORMAT('%t', (codigo_entidad, fecha_corte, tipo_de_persona, sexo, grupo_etnico, tipo_de_garantia, producto_de_credito, plazo_de_credito, antiguedad_de_la_empresa, tipo_de_tasa, rango_monto_desembolsado, clase_deudor, codigo_ciiu,
    tasa_efectiva_promedio, montos_desembolsados, numero_de_creditos))) AS llaves_con_sus_valores
FROM staging.stg_w9zh_vetq;
