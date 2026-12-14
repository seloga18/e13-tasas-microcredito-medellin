-- Cifras de control del staging de w9zh_vetq: filas antes y después,
-- vacíos que ya venían, textos que no convirtieron y nulos nuevos por regla.
SELECT '01 filas en el bruto' AS control, COUNT(*) AS valor FROM bruto.w9zh_vetq
UNION ALL SELECT '02 filas en el staging', COUNT(*) FROM staging.stg_w9zh_vetq
UNION ALL SELECT '03 id_fila repetidos en el staging', COUNT(*) - COUNT(DISTINCT id_fila) FROM staging.stg_w9zh_vetq
-- T1 · tasa
UNION ALL SELECT '04 T1 tasa: ya venía vacía', COUNTIF(tasa_efectiva_promedio IS NULL) FROM bruto.w9zh_vetq
UNION ALL SELECT '05 T1 tasa: tenía texto y no convirtió', COUNTIF(tasa_efectiva_promedio IS NOT NULL AND SAFE_CAST(tasa_efectiva_promedio AS NUMERIC) IS NULL) FROM bruto.w9zh_vetq
-- T1 · margen
UNION ALL SELECT '06 T1 margen: ya venía vacío', COUNTIF(margen_adicional_a_la IS NULL) FROM bruto.w9zh_vetq
UNION ALL SELECT '07 T1 margen: tenía texto y no convirtió', COUNTIF(margen_adicional_a_la IS NOT NULL AND SAFE_CAST(margen_adicional_a_la AS NUMERIC) IS NULL) FROM bruto.w9zh_vetq
-- T1 · monto
UNION ALL SELECT '08 T1 monto: ya venía vacío', COUNTIF(montos_desembolsados IS NULL) FROM bruto.w9zh_vetq
UNION ALL SELECT '09 T1 monto: tenía texto y no convirtió', COUNTIF(montos_desembolsados IS NOT NULL AND SAFE_CAST(montos_desembolsados AS NUMERIC) IS NULL) FROM bruto.w9zh_vetq
-- T1 · número de créditos
UNION ALL SELECT '10 T1 créditos: ya venía vacío', COUNTIF(numero_de_creditos IS NULL) FROM bruto.w9zh_vetq
UNION ALL SELECT '11 T1 créditos: tenía texto y no convirtió', COUNTIF(numero_de_creditos IS NOT NULL AND SAFE_CAST(numero_de_creditos AS INT64) IS NULL) FROM bruto.w9zh_vetq
-- T2 · fecha
UNION ALL SELECT '12 T2 fecha: ya venía vacía', COUNTIF(fecha_corte IS NULL) FROM bruto.w9zh_vetq
UNION ALL SELECT '13 T2 fecha: tenía texto y no convirtió', COUNTIF(fecha_corte IS NOT NULL AND SAFE_CAST(SUBSTR(fecha_corte, 1, 10) AS DATE) IS NULL) FROM bruto.w9zh_vetq
UNION ALL SELECT '14 T2 fechas de corte distintas antes', COUNT(DISTINCT fecha_corte) FROM bruto.w9zh_vetq
UNION ALL SELECT '15 T2 fechas de corte distintas después', COUNT(DISTINCT fecha_corte) FROM staging.stg_w9zh_vetq
-- T3 · tasa en cero
UNION ALL SELECT '16 T3 tasas en 0 en el bruto', COUNTIF(SAFE_CAST(tasa_efectiva_promedio AS NUMERIC) = 0) FROM bruto.w9zh_vetq
UNION ALL SELECT '17 T3 tasas nulas en el staging', COUNTIF(tasa_efectiva_promedio IS NULL) FROM staging.stg_w9zh_vetq
UNION ALL SELECT '18 T3 tasas en 0 en el staging', COUNTIF(tasa_efectiva_promedio = 0) FROM staging.stg_w9zh_vetq
ORDER BY control;
