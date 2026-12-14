# Prompt para escribir tu SQL con ayuda de IA · S4 y S5

Análisis de Datos Intermedio · Estud-IA (Capa 2)

La IA te puede ayudar a escribir el SQL, pero no conoce tu fuente ni sabe qué decidió tu equipo. Eso lo pones tú en la **ficha**. Lo que te devuelva es un **borrador**: lo corres, compruebas las cifras de control y lo puedes explicar línea por línea. Si no lo puedes explicar, no va al repositorio.

## Cómo se usa

1. Llena la ficha (mensaje 1) en este archivo, con tu equipo. Si no sabes qué poner en una línea, esa es la decisión que les falta: resuélvanla antes de pedir SQL.
2. Abre una conversación nueva en tu asistente de IA y pega el mensaje 1 completo.
3. Pega el mensaje del paso en el que vas, con sus espacios llenos. En una conversación nueva, pega otra vez el mensaje 1 antes del paso.
4. Guarda el SQL en `sql/`, córrelo con `bq query --use_legacy_sql=false < sql/archivo.sql` y compara las cifras con lo que esperabas.
5. Anota en la bitácora (al final) qué te propuso, qué comprobaste y qué cambiaste. Este archivo va en tu pull request, con la ficha llena.

| Paso del prompt | Para qué | Guía |
|---|---|---|
| A | Tu staging: `sql/stg_….sql` | S4, pasos 6 y 7 |
| B | Cifras de control del staging: `sql/controles_stg.sql` | S4, paso 9 |
| C | Granularidad y llave, antes del hecho | S5, paso 2 |
| D | Tu hecho: `sql/fct_….sql` | S5, paso 3 |
| E | Una dimensión: `sql/dim_….sql` | S5, pasos 5 y 7 |
| F | Cifras de control del mart: `sql/controles_mart.sql` | S5, paso 8 |
| G | La consulta de tu indicador, con CTE | S5, paso 9 |
| Error | Cuando algo no corre | Cualquier paso |

> **Nunca pegues** en la IA tu `.env`, tokens ni contraseñas. Si tu fuente trae datos de personas (nombres, documentos, direcciones, coordenadas, etnia, EPS…), en las filas de ejemplo cámbialos por `XXX`.

### Para llenar la ficha (en Cloud Shell)

| Necesitas | Comando |
|---|---|
| Las columnas del bruto | `bq show --schema bruto.TU_TABLA` |
| Tres filas de ejemplo | `bq --format=prettyjson head -n 3 bruto.TU_TABLA` |
| Los valores de una columna, para ver rarezas | `bq query --use_legacy_sql=false 'SELECT columna, COUNT(*) AS filas FROM bruto.TU_TABLA GROUP BY 1 ORDER BY 2 DESC LIMIT 30'` |
| Las columnas de tu staging (S5) | `bq show --schema staging.stg_TU_TABLA` |

`bq show` y `bq head` no gastan cuota: leen la tabla sin consultarla. `bq head` no funciona sobre vistas; para ver filas del staging usa la pestaña Preview del bruto o una consulta con las columnas que necesitas.

---

## Mensaje 1 · Instrucciones y ficha de tu fuente

Llena lo que está entre corchetes. Lo demás no lo cambies.

```text
Vas a ayudarme a escribir SQL para mi proyecto del curso Análisis de Datos Intermedio (Estud-IA). Trabajo en BigQuery, en la zona de pruebas (Sandbox), y corro cada archivo desde Cloud Shell con: bq query --use_legacy_sql=false < sql/archivo.sql. Respóndeme en español.

REGLAS PARA TI
1. Usa solo las tablas y columnas de mi ficha, con esos nombres exactos. No inventes columnas.
2. Si a la ficha le falta algo que necesitas (qué representa una fila, la llave, una regla, la clave de una dimensión) o un campo sigue entre corchetes [ ] o empieza con «ej.:», no lo supongas: hazme hasta 3 preguntas y espera mi respuesta antes de escribir SQL.
3. Zona de pruebas: nada de INSERT, UPDATE, DELETE ni MERGE. El staging es CREATE OR REPLACE VIEW staging.stg_<tabla>; el mart es CREATE OR REPLACE TABLE mart.<tabla> AS SELECT.
4. Al principio de cada archivo, en comentarios, cada regla con palabras: T1, T2… en el staging; H1, H2… en el hecho; la regla de la clave en la dimensión. En la línea que aplica una regla, un comentario con su código.
5. Convierte con SAFE_CAST, nunca con CAST. No rellenes vacíos con 0 ni con texto: un nulo dice «no sé». Para un valor que significa «no hay dato», NULLIF.
6. El staging no quita filas: una fila del bruto = una fila del staging, salvo que yo te dé una regla escrita para quitar alguna; en ese caso, dime cuántas quita. Conserva el campo que identifica la fila del bruto como id_fila (en datos.gov.co es socrata_id) y conserva archivo_origen.
7. Para dejar una fila por llave usa ROW_NUMBER() con un ORDER BY que tenga desempate (id_fila). Si las copias de una llave traen valores distintos, márcalas en una columna; no escojas una en silencio.
8. Si un resultado trae filas de más, no lo tapes con DISTINCT ni con GROUP BY: dime qué clave se repite y dónde se corrige.
9. En las consultas de control usa LEFT JOIN para no perder filas sin pareja, y numera los controles 01, 02… para que ORDER BY no los desordene.
10. Para explorar no uses SELECT * sobre toda la tabla: LIMIT no reduce lo que se procesa.

CÓMO RESPONDES, EN ESTE ORDEN
a) Preguntas, solo si falta algo (regla 2). Si preguntas, no escribas SQL todavía.
b) El archivo completo en un solo bloque de código, con su nombre (sql/…) en la primera línea de comentario.
c) Qué hace cada regla, en una línea cada una y sin jerga.
d) Las cifras de control: la consulta, qué valor debería salir si todo está bien y qué significa si sale otro.
e) Las filas para la tabla del README.
f) Dos preguntas que yo debería poder responder sobre este SQL antes de hacer commit. No me des las respuestas.

FICHA DE MI FUENTE
Equipo: E13
Pregunta del proyecto: ¿Qué entidades le prestan más barato a las microempresas de Medellín en crédito productivo, y cómo cambian sus tasas mes a mes desde enero de 2025?
Usuario y decisión: el equipo de fortalecimiento empresarial de la Secretaría de Desarrollo Económico de Medellín decide cada mes qué entidades y productos de crédito productivo recomienda a los microempresarios.
Fuente: Superfinanciera · Tasas de interés activas por tipo de crédito (histórico) · https://www.datos.gov.co/resource/w9zh-vetq.json · filtro: fecha_corte >= '2025-01-01', codigo_municipio=05001, tama_o_de_empresa=Microempresa, tipo_de_cr_dito=Crédito productivo
Qué representa una fila del bruto: el total de una semana (fecha_corte) de los créditos productivos que una entidad desembolsó a microempresas de Medellín para una misma combinación de producto, plazo, garantía, tipo de persona, rango de monto, CIIU y otras categorías. No es un crédito individual, aunque muchas filas tienen numero_de_creditos = 1.
Campo que identifica una fila: socrata_id
Tabla en el bruto: bruto.w9zh_vetq
Filas en el bruto (COUNT en BigQuery = traídas en conteos.csv): 57835
Columnas del bruto (salida de bq show --schema): socrata_id, socrata_creado, socrata_actualizado, socrata_version, tipo_entidad, nombre_tipo_entidad, codigo_entidad, nombre_entidad, fecha_corte, tipo_de_persona, sexo, tama_o_de_empresa, tipo_de_cr_dito, tipo_de_garant_a, producto_de_cr_dito, plazo_de_cr_dito, tasa_efectiva_promedio, margen_adicional_a_la, montos_desembolsados, numero_de_creditos, grupo_etnico, antiguedad_de_la_empresa, tipo_de_tasa, rango_monto_desembolsado, clase_deudor, codigo_ciiu, codigo_municipio, archivo_origen (todas STRING)
Tres filas de ejemplo (salida de bq head; datos de personas cambiados por XXX):
{"socrata_id":"row-qxjg-rj9y~anxz","tipo_entidad":"1","nombre_tipo_entidad":"BC-ESTABLECIMIENTO BANCARIO","codigo_entidad":"7","nombre_entidad":"Bancolombia","fecha_corte":"2026-08-28T00:00:00.000","tipo_de_persona":"Natural","sexo":"XXX","tama_o_de_empresa":"Microempresa","tipo_de_cr_dito":"Crédito productivo","tipo_de_garant_a":"Garantía fondo nacional de garantías (FNG)","producto_de_cr_dito":"Crédito productivo urbano (sin recursos de redescuento)","plazo_de_cr_dito":"Más de 1 año y hasta 3 años","tasa_efectiva_promedio":"47.47","margen_adicional_a_la":"0.0","montos_desembolsados":"33400000","numero_de_creditos":"1","grupo_etnico":"XXX","antiguedad_de_la_empresa":"más de 10 años","tipo_de_tasa":"FS","rango_monto_desembolsado":"Mayor a 12 SMLMV y menor o igual a 25 SMLMV","clase_deudor":"Deudor de la entidad","codigo_ciiu":"8299","codigo_municipio":"05001"}
{"socrata_id":"row-kmhk_jdkn_de4d","tipo_entidad":"1","nombre_tipo_entidad":"BC-ESTABLECIMIENTO BANCARIO","codigo_entidad":"7","nombre_entidad":"Bancolombia","fecha_corte":"2026-08-28T00:00:00.000","tipo_de_persona":"Natural","sexo":"XXX","tama_o_de_empresa":"Microempresa","tipo_de_cr_dito":"Crédito productivo","tipo_de_garant_a":"Garantía fondo nacional de garantías (FNG)","producto_de_cr_dito":"Crédito productivo urbano (sin recursos de redescuento)","plazo_de_cr_dito":"Más de 1 año y hasta 3 años","tasa_efectiva_promedio":"50.06","margen_adicional_a_la":"0.0","montos_desembolsados":"11600000","numero_de_creditos":"1","grupo_etnico":"XXX","antiguedad_de_la_empresa":"más de 10 años","tipo_de_tasa":"FS","rango_monto_desembolsado":"Mayor a 6 SMLMV y menor o igual a 12 SMLMV","clase_deudor":"Deudor de la entidad","codigo_ciiu":"8299","codigo_municipio":"05001"}
(Cambia estas filas por las de tu bq head si quieres; estas salieron de la API con el mismo filtro.)
Lo raro que vimos en la fuente, con cifra (formatos, vacíos, nombres escritos distinto, copias):
- Todos los números y la fecha llegan como texto; fecha_corte trae hora (T00:00:00.000) y siempre es 00:00.
- 254 filas con tasa_efectiva_promedio = 0.0, todas de Bold C.F. (de 3.048 filas de esa entidad).
- La fuente no trae un id de negocio: falta comprobar si una misma combinación de entidad, fecha y categorías se repite con distinto socrata_id.
- 15 entidades; Mibanco (16.215 filas), Bancamía (9.623) y Bancolombia (8.595) son las que más filas tienen.
Columnas con datos de personas que no deben pasar al staging: ninguna. sexo y grupo_etnico pasan solo porque son parte de la llave; el proyecto no los analiza.
Indicadores del brief: 1. Tasa efectiva promedio ponderada por monto desembolsado, por entidad y mes 2. Participación de cada entidad en el monto y en el número de créditos desembolsados 3. Diferencia mensual entre la tasa de cada entidad y el promedio del mercado en Medellín

Por ahora no escribas SQL. Responde «Listo» y dime qué le falta a la ficha, si le falta algo. Después te pido cada paso.
```

---

## Paso A · S4 · Tu staging

Antes de llenarlo: guía de la S4, paso 6. Si no puedes decir la regla con palabras y con una fila de ejemplo, todavía no está lista para el SQL.

```text
PASO A: escribe sql/stg_[tabla].sql, la vista staging.stg_[tabla].

Mis reglas, con palabras y una fila de ejemplo:
T1: [ej.: año, mes y cargos pasan de texto a número] · Antes: [ej.: "2018", "Enero"] · Después: [ej.: 2018, 1]
T2: [ ] · Antes: [ ] · Después: [ ]
T3 (si hay): [ ]
Columnas que pasan sin cambio: [ ]
Columnas que no paso al staging y por qué: [ ]

Usa esta forma:
-- Staging de TU_TABLA
-- Origen: bruto.TU_TABLA, cargado tal como llegó de la API (todo es texto).
-- T1 ...
-- T2 ...
CREATE OR REPLACE VIEW staging.stg_TU_TABLA AS
SELECT
  socrata_id AS id_fila,                                   -- identifica la fila
  columna_que_pasa_igual,
  SAFE_CAST(columna_texto AS INT64) AS columna_numero,     -- T1
  CASE TRIM(columna) WHEN 'así llega' THEN 'así queda' ELSE TRIM(columna) END AS columna,  -- T2
  archivo_origen
FROM bruto.TU_TABLA;
```

## Paso B · S4 · Cifras de control del staging

```text
PASO B: escribe sql/controles_stg.sql para el staging que hicimos.
Quiero una fila por control: filas en el bruto y en el staging, y para cada regla una cifra antes y después.
- Para cada SAFE_CAST, separa los que ya venían vacíos de los que tenían texto y no convirtieron.
- Para cada CASE, valores distintos antes y después.
Lo que espero ver: [ej.: las mismas filas; 25 municipios pasan a 24; 0 meses sin convertir]

Usa esta forma:
SELECT '01 filas en el bruto' AS control, COUNT(*) AS valor FROM bruto.TU_TABLA
UNION ALL SELECT '02 filas en el staging', COUNT(*) FROM staging.stg_TU_TABLA
UNION ALL SELECT '03 T1: no convirtió', COUNTIF(columna_texto IS NOT NULL AND SAFE_CAST(columna_texto AS INT64) IS NULL) FROM bruto.TU_TABLA
UNION ALL SELECT '04 T2: valores antes', COUNT(DISTINCT columna) FROM bruto.TU_TABLA
UNION ALL SELECT '05 T2: valores después', COUNT(DISTINCT columna) FROM staging.stg_TU_TABLA
ORDER BY control;

Si algún control de conversión no da 0, dame también la consulta para ver qué valores del bruto no convirtieron y cuántas filas tiene cada uno.
```

---

## Paso C · S5 · Granularidad y llave

Este paso no escribe el hecho: comprueba si tu llave se repite antes de decidir qué hacer.

```text
PASO C: ayúdame a comprobar la granularidad de mi hecho. Todavía no escribas el hecho.
Mi staging: staging.stg_[tabla] · Columnas (salida de bq show --schema): [pega aquí]
Una fila de mi hecho = [con palabras, ej.: el cargo de un servicio para un municipio, un sector y un estrato en un mes]
Llave natural (columnas del staging que identifican esa fila): [ ]
Medida(s) que voy a sumar o promediar: [ ]

Dame:
1. La consulta que cuenta filas y llaves distintas en el staging.
2. Si filas > llaves, la consulta que separa las llaves con copias exactas de las llaves cuyas copias traen valores distintos, con 5 ejemplos de cada una.
No decidas cuál fila se queda: lo decido yo con las cifras.
```

## Paso D · S5 · Tu hecho

```text
PASO D: escribe sql/fct_[hecho].sql, la tabla mart.fct_[hecho].
Lo que salió en el paso C: filas [ ] · llaves [ ] · llaves con copias exactas [ ] · llaves con valores distintos [ ]
H1 Cuál fila se queda cuando una llave se repite: [ej.: la de fecha de actualización más reciente; desempate id_fila]
H2 Qué hago con las llaves cuyas copias traen valores distintos: [ej.: las marco en una columna y los indicadores las excluyen]
Columnas que lleva el hecho: [la llave, las medidas, id_fila, archivo_origen…]

Usa esta forma:
-- Hecho TU_HECHO. Granularidad: una fila = … (con palabras).
-- Llave natural: columna1, columna2, columna3.
-- H1 Una fila por llave. Orden: columna_criterio (y el desempate: id_fila).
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
SELECT columna1, columna2, columna3, medida1, filas_llave AS filas_en_staging, id_fila
FROM numeradas
WHERE n_copia = 1;

Dame también la consulta que comprueba que en el hecho llaves = filas.
```

## Paso E · S5 · Una dimensión

Pon solo las dimensiones que tu pregunta usa (una o dos). Pide una por mensaje.

```text
PASO E: escribe sql/dim_[dimensión].sql, la tabla mart.dim_[dimensión].
Para qué la necesita mi pregunta: [ ]
Una fila de la dimensión = [ej.: un municipio] · Clave: [ ] (no se puede repetir)
De dónde sale: [mi staging, u otra tabla: staging.stg_… con sus columnas]
Cómo cruza con el hecho: mart.fct_[hecho].[columna] = [columna de la dimensión]
Regla de la clave (tildes, mayúsculas, ceros a la izquierda, excepciones): [ ]
Atributos que lleva: [ ]

Si la clave se puede repetir con atributos distintos, no uses DISTINCT: dime cuántas claves se repiten y propón una regla con ROW_NUMBER que yo pueda escribir con palabras.
Si es una dimensión de fecha o de mes, genérala con GENERATE_DATE_ARRAY entre el primer y el último periodo del hecho.

Usa esta forma:
-- Dimensión TU_DIMENSION: una fila por … Clave: … (no se puede repetir).
-- Regla de la clave: cómo se escribe para que cruce con el hecho.
CREATE OR REPLACE TABLE mart.dim_TU_DIMENSION AS
SELECT DISTINCT
  clave,
  atributo1,
  atributo2
FROM staging.stg_TU_TABLA;
```

## Paso F · S5 · Cifras de control del mart

```text
PASO F: escribe sql/controles_mart.sql para mi hecho y mi(s) dimensión(es).
Hecho: mart.fct_[ ] · llave: [ ] · medida para sumar: [ ]
Dimensión: mart.dim_[ ] · clave: [ ] · se une con el hecho por: [ ]
Si tengo más de una dimensión, un bloque de controles para cada una.

Usa esta forma:
WITH unido AS (
  SELECT f.medida1, d.clave AS clave_dim
  FROM mart.fct_TU_HECHO AS f
  LEFT JOIN mart.dim_TU_DIMENSION AS d ON d.clave = f.clave
)
SELECT '01 filas en el staging' AS control, COUNT(*) AS valor FROM staging.stg_TU_TABLA
UNION ALL SELECT '02 filas en el hecho', COUNT(*) FROM mart.fct_TU_HECHO
UNION ALL SELECT '03 llaves repetidas en el hecho',
  COUNT(*) - COUNT(DISTINCT FORMAT('%t', (columna1, columna2, columna3))) FROM mart.fct_TU_HECHO
UNION ALL SELECT '04 claves repetidas en la dimension', COUNT(*) - COUNT(DISTINCT clave) FROM mart.dim_TU_DIMENSION
UNION ALL SELECT '05 filas del hecho sin dimension', COUNTIF(clave_dim IS NULL) FROM unido
UNION ALL SELECT '06 filas despues del JOIN', COUNT(*) FROM unido
UNION ALL SELECT '07 suma antes del JOIN', CAST(ROUND(SUM(medida1)) AS INT64) FROM mart.fct_TU_HECHO
UNION ALL SELECT '08 suma despues del JOIN', CAST(ROUND(SUM(medida1)) AS INT64) FROM unido
ORDER BY control;
```

## Paso G · S5 · La consulta de tu indicador

```text
PASO G: escribe sql/indicador_[nombre].sql con una CTE.
Indicador (del brief, con palabras): [ ]
Qué filas entran: [el filtro, ej.: estrato 3, octubre de 2026, sin llaves en conflicto]
Cómo se agrupa: [por qué atributo de qué dimensión]
Dame también la cifra de control: cuántas filas entran a la CTE y cuántas filas del hecho suma el resultado. Tienen que ser iguales.
```

---

## Si te sale un error

```text
ERROR: corrí sql/[archivo].sql y salió esto:
[pega el mensaje completo]
El archivo que corrí:
[pega el SQL]
Explícame la causa en una frase y dime qué línea cambio. No reescribas todo el archivo.
```

---

## Bitácora de uso de IA

Una fila por paso. Va en tu pull request.

| Paso | Qué me propuso | Qué comprobé (cifra) | Qué cambié y por qué |
|---|---|---|---|
| A | La vista staging.stg_w9zh_vetq con T1 (números), T2 (fecha) y T3 (tasa 0 a nulo) | En la API: 254 tasas en 0.0 y 57.835 filas con el filtro. En BigQuery: [pon tus cifras] | Primero quité sexo y grupo_etnico; en la S5 los devolví porque son parte de la llave |
| B | sql/controles_stg.sql con 18 controles: filas, vacíos, no convertidos y nulos nuevos | [pon los valores que te dio bq query] | Separé «ya venía vacío» de «no convirtió» para cada SAFE_CAST |
| C | Contar filas y llaves distintas con la llave de 13 columnas | En la API: sin sexo y grupo_etnico la llave se repite (hasta 5 filas); con ellas, 57.835 llaves = 57.835 filas | Devolví sexo y grupo_etnico al staging |
| D | mart.fct_desembolsos con ROW_NUMBER por la llave y desempate id_fila | 07 filas en el hecho = 57.835 [confirma en BigQuery] | Agregué la columna mes (H2) para los indicadores mensuales |
| E | | | |
| F | | | |
| G | sql/indicador_1.sql: tasa ponderada por monto, por entidad, 2026 | 04 = 27.296 filas que entran; 15 entidades (BigQuery, 2026-12-14) | Ponderé por monto en vez de promediar filas: cada fila agrupa créditos de distinto tamaño |
