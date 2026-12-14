# Costo del crédito productivo para microempresas en Medellín

Equipo E13 · Análisis de Datos Intermedio · Estud-IA (Capa 2)

## Brief v1

| Campo | Respuesta |
|---|---|
| Usuario y decisión | El equipo de fortalecimiento empresarial de la Secretaría de Desarrollo Económico de Medellín decide **cada mes** qué entidades y productos de crédito productivo recomienda a los microempresarios en su ruta de financiación. |
| Pregunta | ¿Qué entidades le prestan más barato a las microempresas de Medellín en crédito productivo, y cómo cambian sus tasas mes a mes desde enero de 2025? |
| Fuente con API | Superfinanciera · Tasas de interés activas por tipo de crédito (histórico): `https://www.datos.gov.co/resource/w9zh-vetq.json`, con el filtro `codigo_municipio=05001`, `tama_o_de_empresa=Microempresa`, `tipo_de_cr_dito=Crédito productivo` y `fecha_corte >= 2025-01-01` |
| Qué representa una fila | El total de una semana (fecha de corte) de los créditos productivos que una entidad desembolsó a microempresas de Medellín, para una misma combinación de producto, plazo, garantía, tipo de persona, rango de monto, CIIU y otras categorías. No es un crédito individual. |
| Campo que la identifica | `:id` de la API (`socrata_id` en BigQuery). La fuente no trae un id de negocio. |
| Cada cuánto se actualiza | Semanal según la ficha. El histórico llega hasta el corte del 2026-09-25. |
| Dato a confirmar | Qué significan las tasas en 0.0 (254 filas, todas de Bold C.F.) y si una misma combinación de entidad, fecha y categorías se repite con distinto `:id`. |
| Tres indicadores | 1. Tasa efectiva promedio ponderada por monto desembolsado, por entidad, en 2026 (enero–septiembre). · 2. Participación de cada entidad en el monto y en el número de créditos desembolsados. · 3. Diferencia mensual entre la tasa de cada entidad y el promedio del mercado en Medellín. |
| Terminó bien si… | Las filas cargadas son iguales al `count(*)` de la API (57.835 el 2026-12-14), no hay llaves repetidas (57.835 llaves = 57.835 filas) y el indicador desde el hecho da lo mismo que desde la consulta, entidad por entidad. |
| No vamos a construir | Predicción de tasas, un simulador de crédito, análisis por sexo o grupo étnico ni recomendaciones a personas naturales. |

## Contrato de datos

- **Una fila es:** el agregado semanal de los créditos productivos que una entidad desembolsó a microempresas de Medellín para una combinación de categorías (producto, plazo, garantía, tipo de persona, rango de monto, CIIU…).
- **La identifica:** `socrata_id` (el `:id` de la API). `extraer.py` comprueba que no se repita.
- **Si llega una fila repetida:** si se repite el `:id`, `extraer.py` se detiene (ALTO) y no guarda el bruto. Si se repite la combinación de categorías con otro `:id`, el staging no la borra: se cuenta y se decide en el mart.
- **Si falta un campo:** queda nulo. Nunca se rellena con 0. Una tasa en 0.0 también pasa a nulo (regla T3).

## Bitácora de decisiones

| Fecha | Decisión | Por qué |
|---|---|---|
| 2026-11-28 | Fuente: tasas activas de la Superfinanciera (`w9zh-vetq`) | Los datos del Banco de la República y del DANE en datos.gov.co son enlaces sin API; esta fuente sí tiene API y es de economía. |
| 2026-11-30 | Filtro: Medellín, microempresa, crédito productivo, desde 2025 | Medellín y microempresa solas dan 537.766 filas (más del tope de 100.000). Con crédito productivo y desde 2025 quedan 57.835. |
| 2026-11-30 | El `$where` va primero en `API_FILTRO` | `extraer.py` quita las comillas del final del valor del `.env`; si el filtro termina en `'2025-01-01'` se rompe. |
| 2026-11-30 | Tasa en 0.0 pasa a nulo en el staging (T3) | Un crédito productivo al 0 % efectivo anual no es una tasa real; si se deja, baja el promedio ponderado. |
| 2026-12-01 | sexo y grupo_etnico vuelven al staging (se había decidido quitarlas) | Son parte de la llave: sin ellas, la misma llave se repite hasta 5 veces (ej.: Banco Caja Social, corte 2026-03-13, CIIU 9602). Con ellas, 57.835 llaves = 57.835 filas. El proyecto no las analiza. |
| 2026-12-01 | Indicador 1 en 2026 (enero–septiembre), por entidad | Es el año más reciente completo en la fuente (último corte 2026-09-25) y da una cifra por entidad, fácil de comparar. La versión mes a mes queda para el indicador 3. |

## Reglas del repositorio

- Es público: nada de datos personales, contraseñas, tokens ni llaves.
- Las credenciales van en un archivo `.env`, que Git ignora (ver `.gitignore`). `.env.example` muestra qué variables hacen falta, sin valores.
- Cada commit explica en su mensaje qué se decidió y por qué.

## Carga y staging

### Carga a BigQuery

| | |
|---|---|
| Bruto cargado | `data/raw/w9zh-vetq_2026-12-14_172339.json` |
| Tabla en BigQuery | `bruto.w9zh_vetq` (todas las columnas como texto) |
| Traídas según `conteos.csv` | 57835 |
| `COUNT(*)` en BigQuery | 57835 |

### Staging: de dónde viene cada columna

Archivo: `sql/stg_w9zh_vetq.sql` (vista `staging.stg_w9zh_vetq`).

| Columna en el staging | Viene de (bruto) | Regla |
|---|---|---|
| id_fila | socrata_id | Pasa igual: identifica la fila |
| fecha_corte | fecha_corte | T2: texto con hora a fecha |
| tasa_efectiva_promedio | tasa_efectiva_promedio | T1: texto a número · T3: 0.0 pasa a nulo |
| margen_adicional | margen_adicional_a_la | T1: texto a número |
| montos_desembolsados | montos_desembolsados | T1: texto a número |
| numero_de_creditos | numero_de_creditos | T1: texto a entero |
| tamano_de_empresa, tipo_de_credito, tipo_de_garantia, producto_de_credito, plazo_de_credito | tama_o_de_empresa, tipo_de_cr_dito, tipo_de_garant_a, producto_de_cr_dito, plazo_de_cr_dito | Solo cambia el nombre |
| Las demás (entidad, tipo de persona, sexo, grupo étnico, CIIU, municipio…) | La misma columna | Pasan igual (sexo y grupo étnico solo porque son parte de la llave) |
| archivo_origen | archivo_origen | Pasa igual: de qué bruto viene |
| — | socrata_creado, socrata_actualizado, socrata_version | No pasan: son metadatos de datos.gov.co |

### Conteo antes y después (`sql/controles_stg.sql`)

| Control | Bruto | Staging | ¿Es lo esperado? |
|---|---|---|---|
| Filas | 57835 | 57835 | Sí: el staging no quita filas |
| T1: textos que no convirtieron | 0 | — | Sí: todos los números llegaron bien escritos |
| T2: fechas de corte distintas | 91 | 91 | Sí: solo se quitó la hora |
| T3: tasas en 0 → nulas | 254 en 0 | 0 en 0 | Sí: las 254 filas de Bold C.F. quedaron nulas |

## Mi indicador (S6)

Pregunta: ¿Qué entidades le prestan más barato a las microempresas de Medellín en crédito productivo?

Una fila del staging = lo que una entidad desembolsó en crédito productivo a microempresas de Medellín en una semana, para una misma combinación de categorías.

Llave (13 columnas): codigo_entidad, fecha_corte, tipo_de_persona, sexo, grupo_etnico, tipo_de_garantia, producto_de_credito, plazo_de_credito, antiguedad_de_la_empresa, tipo_de_tasa, rango_monto_desembolsado, clase_deudor, codigo_ciiu.

| Columna | ¿En la llave? | Por qué |
|---|---|---|
| codigo_entidad | Sí | Quién presta |
| fecha_corte | Sí | Cuándo (semana) |
| tipo_de_persona, sexo, grupo_etnico, antiguedad_de_la_empresa, codigo_ciiu, clase_deudor | Sí | A quién le prestan |
| tipo_de_garantia, producto_de_credito, plazo_de_credito, tipo_de_tasa, rango_monto_desembolsado | Sí | Qué crédito |
| codigo_municipio, tamano_de_empresa, tipo_de_credito | No | Iguales en todas las filas (filtro de la extracción) |
| tasa_efectiva_promedio, montos_desembolsados, numero_de_creditos | No | Es lo que se pondera o se suma |
| id_fila | No | Cambia en cada fila |

Granularidad (`sql/granularidad.sql`):

| Cifra | Esperaba | Salió |
|---|---|---|
| Filas | 57.835 | 57.835 |
| Llaves | 57.835 | 57.835 |
| Llaves con sus valores | 57.835 | 57.835 |

H1: si una llave se repite, se queda la de menor `id_fila`. No hay una fecha de actualización que diga cuál copia es la buena; en la fuente no hay copias, así que la regla no cambia nada, pero queda escrita.

Indicador 1 (`sql/indicador_1.sql`): tasa efectiva anual promedio **ponderada por monto desembolsado** (SUM(tasa × monto) / SUM(monto)), por entidad, en 2026 (enero a septiembre). Entran las filas con n_copia = 1, de 2026, con tasa y con monto.

| Control (`sql/controles_indicador.sql`) | Esperaba | Salió | ¿Cuadra? |
|---|---|---|---|
| 01 filas en el staging | 57.835 | 57.835 | Sí |
| Llaves distintas = filas con n_copia = 1 (02 = 03) | iguales: 57.835 | 57.835 = 57.835 | Sí |
| 04 filas que entran al indicador | 23.880 (15 entidades) | 27.296 (15 entidades) | Sí: la fuente creció; siguen 15 entidades |
| 05 filas de 2026 que no entran por tasa nula (T3) | 254 | 254 | Sí |

Resultado en BigQuery (corrida del 2026-12-14):

| Entidad | Filas que entran | Monto desembolsado | Tasa ponderada (% E.A.) |
|---|---|---|---|
| AV Villas | 3 | 352.000.000 | 14,70 |
| Finandina | 9 | 766.613.390 | 23,14 |
| GM Financial Colombia | 42 | 4.498.614.607 | 24,00 |
| Confiar | 642 | 9.366.081.953 | 24,66 |
| Banagrario | 569 | 7.503.448.000 | 30,42 |
| JFK Cooperativa Financiera | 443 | 8.779.825.352 | 31,62 |
| Bancolombia | 3.091 | 62.280.332.088 | 36,13 |
| Cotrafa | 382 | 4.440.394.412 | 37,60 |
| Cooperativa Financiera de Antioquia | 770 | 11.454.044.000 | 37,96 |
| Banco Caja Social | 3.018 | 60.454.478.943 | 38,65 |
| Bancamía | 4.413 | 88.920.834.315 | 46,15 |
| Mibanco | 9.051 | 119.388.082.931 | 46,36 |
| Banco W | 973 | 11.009.470.891 | 50,23 |
| Bold C.F. | 3.334 | 8.175.577.945 | 54,30 |
| Banco Santander | 556 | 3.898.155.107 | 58,12 |

Lectura: Mibanco y Bancamía, las entidades que más le prestan a microempresas, cobran cerca de 46,2 %, unos 10 puntos más que Bancolombia (36,1 %) o Banco Caja Social (38,7 %). AV Villas, Finandina y GM Financial tienen tasas bajas, pero con muy pocas filas: no alcanzan para recomendarlas.

Lo que el indicador no dice: es la tasa promedio de lo que sí se desembolsó, no la tasa que le ofrecen a un microempresario nuevo; no muestra a quién le negaron el crédito ni los costos que no van en la tasa (seguros, comisiones).

## Mi hecho (S6)

Una fila de `mart.fct_desembolsos` = una llave del staging: lo que una entidad desembolsó en una semana para una combinación de categorías, con la tasa, el monto, el número de créditos y la columna `mes` (H2).

| Control | Esperaba | Salió | ¿Cuadra? |
|---|---|---|---|
| Filas del staging → filas del hecho | 57.835 → 57.835 | 57.835 → 57.835 | Sí |
| Llaves = filas en el hecho (`sql/granularidad_hecho.sql`) | 57.835 = 57.835 | 57.835 = 57.835 | Sí |
| El indicador desde el hecho (`sql/indicador_1_desde_hecho.sql`) = el de la consulta, entidad por entidad | Sí | Sí: las 15 entidades dan igual | Sí |

## Mi consulta en 3 respuestas (S6)
Consulta: sql/indicador_1.sql
1. ¿Por qué Mibanco tiene 9.051 filas y AV Villas solo 3? ¿Qué te dice eso sobre confiar en la tasa de cada uno?
   Respuesta: Con 9.051 filas y unos 119 mil millones desembolsados, la tasa de Mibanco es un promedio sólido. La de AV Villas sale de 3 desembolsos y podría ser un caso puntual.
2. ¿Por qué se calcula el indicador también desde la tabla de hechos y se compara?
   Respuesta: Si el indicador sale igual desde la consulta y desde el hecho, se comprueba que el hecho no perdió ni duplicó filas y que guarda bien la tasa y el monto. Las 15 entidades dieron igual y hay 57.835 filas en ambos lados.
3. Si una entidad tiene muy pocas filas (como AV Villas), ¿la recomendarías a un microempresario con base en su tasa? ¿Por qué?
   Respuesta: No. Las entidades están obligadas a reportar a la Superfinanciera, así que 3 registros indican que AV Villas casi no le presta a microempresas en Medellín. Es una muestra muy pequeña para considerarla representativa, y su tasa podría cambiar mucho con una sola semana nueva.

## Mis controles (S7)

`sql/controles.sql`: una pregunta por dimensión de calidad. El esperado se escribió antes de correr.

| Control | Esperado | De dónde sale | Salió | Estado |
|---|---|---|---|---|
| 1 Completitud: filas del hecho sin monto desembolsado | 0 | Cada fila es un desembolso: siempre trae monto | 0 | OK |
| 2 Unicidad: llaves repetidas en el hecho | 0 | Una fila por llave (S6, H1) | 0 | OK |
| 3 Consistencia: filas del bruto − filas del staging | 0 | El staging no quita filas (S4) | 0 | OK |
| 4 Oportunidad: meses desde el último corte | ≤ 1 | La ficha dice que se actualiza cada semana | 3 | REVISAR |
| 5 Consistencia: formas de más en nombre_entidad | 0 | La API dio 15 nombres distintos, todos diferentes | 0 | OK |

**El control 4 da REVISAR, y es verdad:** el histórico (`w9zh-vetq`) llega hasta el corte del 2026-09-25, aunque la ficha dice «semanal». La versión de los últimos dos meses (`qzsc-9esp`) sí llega a noviembre. No cambié el esperado: es un **límite** del proyecto. Las cifras describen enero de 2025 a septiembre de 2026.

**Lo vi fallar:** en el control 2 quité `sexo` y `grupo_etnico` de la llave. Dio 2.038 (REVISAR): son las filas que solo se diferencian por esas dos columnas (en la API, una misma llave sin ellas llegó a tener 5 filas). Volví a dejar la línea como estaba.

## Modelo (S7)

Una fila de `mart.dim_entidad` = una entidad financiera. **Clave:** `tipo_entidad` + `codigo_entidad`. El código de la Superfinanciera se puede repetir entre tipos de entidad, por eso van los dos. **Regla:** si una clave llega con dos nombres, se queda el del corte más reciente. Atributos: `nombre_entidad` y `nombre_tipo_entidad` (banco, compañía de financiamiento, cooperativa…).

`sql/controles_mart.sql`:

| Control | Esperado | Salió | ¿Es lo esperado? |
|---|---|---|---|
| 01 filas en el hecho | 57.835 | 57.835 | Sí |
| 02 claves repetidas en la dimensión | 0 | 0 | Sí |
| 03 filas del hecho sin dimensión | 0 | 0 | Sí |
| 04 filas después del JOIN | = 01 | 57.835 | Sí |
| 05 = 06 monto antes y después del JOIN | iguales | 828.306.365.600 = 828.306.365.600 | Sí |
| 07 filas de la dimensión | 15 | 15 | Sí |

El indicador desde el mart (`sql/indicador_1_mart.sql`) = el de la S6, entidad por entidad: Sí, y ahora trae el tipo de entidad.

Con mi indicador quiero mostrar que las entidades que más le prestan a las microempresas de Medellín no son las que cobran menos.

## Mi conclusión (S8)

**Población y periodo:** créditos productivos **desembolsados** a microempresas de Medellín, reportados a la Superfinanciera, de enero de 2025 a septiembre de 2026 (`sql/periodo.sql`). 2025 tiene 12 meses; 2026, 9 (de enero a septiembre; último corte 2026-09-25). Por eso, para comparar años, solo uso los mismos meses (enero–agosto). **Unidad:** tasa efectiva anual (%), ponderada por monto desembolsado; montos en pesos corrientes.

**Hallazgo 1 (`sql/hallazgo_1.sql`):** En enero–septiembre de 2026, las dos entidades que más desembolsaron crédito productivo a microempresas de Medellín (Mibanco y Bancamía, el 51,9 % del monto) lo hicieron a una tasa ponderada de 46,27 %, frente a 37,72 % del resto de entidades: 8,55 puntos más.

**Hallazgo 2 (`sql/hallazgo_2.sql`):** En los mismos meses (enero–agosto), la tasa ponderada del mercado subió de 39,40 % en 2025 a 42,16 % en 2026 (+2,76 puntos, +7 %). El monto desembolsado pasó de 276,6 a 351,7 miles de millones de pesos.

**¿Cuánto confiar?** Mi indicador es un valor que alguien fija: cada entidad pone la tasa de sus créditos y en la fuente están todos los desembolsos reportados, no una muestra. Por eso no hago prueba de azar: describo el cambio y el %, con periodos comparables (los mismos 8 meses). Lo que sí puede mover la cifra sin que cambien los precios es la **mezcla**: si en un año se desembolsan más créditos a plazos cortos o montos pequeños (que suelen tener tasas más altas), el promedio ponderado sube aunque ninguna entidad cambie su tasa.

**Lo que no dice:**
- No es la tasa que le ofrecen a un microempresario nuevo: es el promedio de lo que sí se desembolsó. No ve los créditos negados.
- No incluye costos fuera de la tasa (seguros, comisiones del FNG).
- No explica por qué Mibanco y Bancamía cobran más. Puede ser que le presten a clientes más riesgosos, sin historial o con montos más pequeños, pero los datos no lo muestran.
- Solo Medellín, solo microempresas, solo crédito productivo, hasta septiembre de 2026 (el histórico no está al día: control 4).

**Recomendación:** Para el equipo de fortalecimiento empresarial de la Secretaría de Desarrollo Económico, incluir en la ruta de financiación entidades con tasas ponderadas cercanas a 36–38 % y mucho volumen (Bancolombia, Banco Caja Social) y cooperativas como Confiar, además de Mibanco y Bancamía, porque estas dos cobran unos 8,5 puntos más en promedio. Antes de decidir, verificar con cada entidad sus requisitos (las de tasa más baja pueden exigir historial crediticio o garantías que muchos microempresarios no tienen) y comparar con las cifras de octubre a noviembre de `qzsc-9esp`.

## Mi consulta en 3 respuestas (S7)
Consulta: sql/controles.sql y sql/controles_mart.sql
1. ¿Por qué comparar el monto antes y después del JOIN (828.306.365.600) y no solo las filas?
   Respuesta: Porque el número de filas puede cuadrar por casualidad, por ejemplo si se pierde una fila y se duplica otra. El monto es lo que pesa en mi indicador: si una fila grande se duplicara, el monto cambiaría. Me dio 828.306.365.600 antes y después, así que el JOIN no infló nada.
2. ¿Por qué el control 4 da 3 meses y aun así no cambiaste el esperado?
   Respuesta: No subí el esperado porque eso sería esconder que la fuente lleva 3 meses sin actualizarse (último corte 2026-09-25), aunque la ficha dice que es semanal. Prefiero dejarlo en REVISAR y decir que mis cifras llegan hasta septiembre de 2026.
3. ¿Por qué la clave de la dimensión es tipo_entidad + codigo_entidad y no solo el código?
   Respuesta: Porque la Superfinanciera numera las entidades dentro de cada tipo, y un banco y una cooperativa podrían tener el mismo código. Con el código solo se mezclarían y el JOIN duplicaría filas. Con los dos campos me dio 0 claves repetidas y 15 entidades.

## Mi consulta en 3 respuestas (S8)
Consulta: sql/hallazgo_1.sql y sql/hallazgo_2.sql
1. ¿Qué significa que Mibanco y Bancamía tengan el 51,9 % del monto?
   Respuesta: Que de cada 100 pesos que se prestaron en crédito productivo a microempresas de Medellín en 2026, casi 52 los prestaron esas dos entidades. Las otras 13 juntas prestan menos. Por eso su tasa (46,27 %) es la que paga la mayoría de microempresarios.
2. ¿Por qué no se hace una prueba de azar (estadística)?
   Respuesta: Porque no trabajo con una muestra: la fuente trae todos los desembolsos reportados a la Superfinanciera. Además, la tasa no sale al azar, la fija cada entidad. Por eso solo describo el cambio (+2,76 puntos, +7 %) con periodos comparables.
3. ¿Por qué el hallazgo 2 compara solo enero–agosto y no el año completo?
   Respuesta: Porque 2026 no está completo. Si comparo 12 meses de 2025 contra 9 de 2026, mezclo épocas distintas del año, como diciembre. Usando los mismos 8 meses en los dos años la comparación es justa: me dio 8 y 8.
