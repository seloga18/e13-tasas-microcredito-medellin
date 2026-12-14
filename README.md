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
| Cada cuánto se actualiza | Semanal según la ficha. El histórico llega hasta el corte del 2026-08-28. |
| Dato a confirmar | Qué significan las tasas en 0.0 (254 filas, todas de Bold C.F.) y si una misma combinación de entidad, fecha y categorías se repite con distinto `:id`. |
| Tres indicadores | 1. Tasa efectiva promedio ponderada por monto desembolsado, por entidad y mes. · 2. Participación de cada entidad en el monto y en el número de créditos desembolsados. · 3. Diferencia mensual entre la tasa de cada entidad y el promedio del mercado en Medellín. |
| Terminó bien si… | Las filas en BigQuery son iguales a las traídas en `conteos.csv` (57.835 el 2026-12-14) y sale una tabla mensual con las entidades ordenadas por tasa ponderada. |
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
| 2026-12-01 | sexo y grupo_etnico no pasan al staging | Muchas filas tienen numero_de_creditos = 1: son casi un crédito individual. El proyecto no analiza esas variables. |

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
| Las demás (entidad, tipo de persona, CIIU, municipio…) | La misma columna | Pasan igual |
| archivo_origen | archivo_origen | Pasa igual: de qué bruto viene |
| — | socrata_creado, socrata_actualizado, socrata_version | No pasan: son metadatos de datos.gov.co |
| — | sexo, grupo_etnico | No pasan: muchas filas son de un solo crédito y el proyecto no los usa |

### Conteo antes y después (`sql/controles_stg.sql`)

| Control | Bruto | Staging | ¿Es lo esperado? |
|---|---|---|---|
| Filas | 57835 | 57835 | Sí: el staging no quita filas |
| T1: textos que no convirtieron | 0 | — | Sí: todos los números llegaron bien escritos |
| T2: fechas de corte distintas | 91 | 91 | Sí: solo se quitó la hora |
| T3: tasas en 0 → nulas | 254 en 0 | 0 en 0 | Sí: las 254 filas de Bold C.F. quedaron nulas |
