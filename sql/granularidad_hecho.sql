-- En el hecho, llaves = filas (S6, paso 8). Espero 54376 = 54376.
SELECT
  COUNT(*) AS filas,
  COUNT(DISTINCT FORMAT('%t', (codigo_entidad, fecha_corte, tipo_de_persona, sexo, grupo_etnico, tipo_de_garantia, producto_de_credito, plazo_de_credito, antiguedad_de_la_empresa, tipo_de_tasa, rango_monto_desembolsado, clase_deudor, codigo_ciiu))) AS llaves,
  COUNTIF(filas_en_staging > 1) AS llaves_que_tenian_copias
FROM mart.fct_desembolsos;
