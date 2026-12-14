# Bitácora · E13

Una línea por decisión: qué decidí · por qué · qué cifra lo comprueba.

- 2026-12-01 · Dejé la llave de 13 columnas, con sexo y grupo_etnico, y la regla H1 «se queda la de menor id_fila» · sin sexo y grupo_etnico la misma llave se repetía hasta 5 veces; con ellas no hay copias y ninguna columna dice cuál copia sería la buena · 57.835 llaves = 57.835 filas con n_copia = 1.
- 2026-12-14 · Usé las cifras de mi propia extracción y no las de la guía · la fuente se actualizó y ahora trae más filas; la primera corrida se cortó por un error 503 del servidor y quedó registrada como incompleta · conteos.csv: 37.000 de 57.835 (incompleta) y 57.835 de 57.835 (completa); en BigQuery, 27.296 filas entran al indicador (antes 23.880).
- 2026-12-03 · El control de oportunidad queda en REVISAR y lo escribo como límite · la ficha dice «semanal», pero el histórico llega hasta el 2026-09-25; no cambio el esperado para que dé OK · 3 meses desde el último corte (esperado ≤ 1).
- 2026-12-03 · La clave de la dimensión entidad es tipo_entidad + codigo_entidad · el código de la Superfinanciera se puede repetir entre tipos de entidad · 0 claves repetidas; filas y monto iguales antes y después del JOIN.
- 2026-12-10 · Comparo solo enero–agosto entre 2025 y 2026 · 2026 llega hasta septiembre (corte 2026-09-25): un año incompleto no se compara con uno completo, y uso los mismos 8 meses de ambos años · sql/periodo.sql: 2025 = 12 meses, 2026 = 9; hallazgo_2: 8 meses y 8 meses.
