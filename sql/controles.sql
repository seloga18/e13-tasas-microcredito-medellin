-- Controles de calidad (S7): una pregunta por dimensión.
-- El esperado se escribe antes de correr y sale de otra parte: la ficha, la API, el bruto o el README.
-- Regla: si valor <= esperado, OK. Si no, REVISAR: no sigo hasta explicarlo.
WITH c AS (
  -- Completitud: toda fila es un desembolso, así que siempre trae monto (README, «Una fila =»).
  SELECT '1 Completitud: filas del hecho sin monto desembolsado' AS control,
    COUNTIF(montos_desembolsados IS NULL) AS valor, 0 AS esperado
  FROM mart.fct_desembolsos
  UNION ALL
  -- Unicidad: el hecho tiene una fila por llave (S6, regla H1).
  SELECT '2 Unicidad: llaves repetidas en el hecho',
    COUNT(*) - COUNT(DISTINCT FORMAT('%t', (codigo_entidad, fecha_corte, tipo_de_persona, sexo, grupo_etnico, tipo_de_garantia, producto_de_credito, plazo_de_credito, antiguedad_de_la_empresa, tipo_de_tasa, rango_monto_desembolsado, clase_deudor, codigo_ciiu))), 0
  FROM mart.fct_desembolsos
  UNION ALL
  -- Consistencia: el staging no quita filas (S4).
  SELECT '3 Consistencia: filas del bruto menos filas del staging',
    (SELECT COUNT(*) FROM bruto.w9zh_vetq) - (SELECT COUNT(*) FROM staging.stg_w9zh_vetq), 0
  UNION ALL
  -- Oportunidad: la ficha dice que se actualiza cada semana; tolero 1 mes de rezago.
  SELECT '4 Oportunidad: meses desde el último corte',
    DATE_DIFF(CURRENT_DATE('America/Bogota'), MAX(fecha_corte), MONTH), 1
  FROM staging.stg_w9zh_vetq
  UNION ALL
  -- Consistencia de categorías: cada entidad escrita de una sola forma (la API dio 15 nombres distintos).
  SELECT '5 Consistencia: formas de más en nombre_entidad',
    COUNT(DISTINCT nombre_entidad)
    - COUNT(DISTINCT UPPER(REGEXP_REPLACE(NORMALIZE(TRIM(nombre_entidad), NFD), r'\p{M}', ''))), 0
  FROM staging.stg_w9zh_vetq
)
SELECT control, valor, esperado, IF(valor <= esperado, 'OK', 'REVISAR') AS estado
FROM c
ORDER BY control;
