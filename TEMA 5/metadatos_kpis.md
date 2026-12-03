\# Metadatos y gobernanza de KPIs (dashboard\_dengue)



Fuente de todas las medidas: `DataSalud.dw` (fact\_casos y dimensiones), cargado desde `dbo.caso\_eq`.

Responsables: completar con los nombres de los integrantes.



| KPI / visual | Fuente | Fórmula (DAX) | Responsable | Criterio de calidad | Control |

|---|---|---|---|---|---|

| CasosDengue2024 (tarjeta) | dw.fact\_casos, dim\_enfermedad, dim\_tiempo | `CALCULATE(SUM(fact\_casos\[casos]), dim\_enfermedad\[origen] = "DENGUE", dim\_tiempo\[ano] = 2024)` | \[completar] | Con segmentador en 2024 el total es 271,531, igual a la suma por grupo etario | sql\_03\_control\_grupo\_etario.sql |

| Participación dengue (matriz) | dw.fact\_casos, dim\_ubicacion | `DIVIDE(\[Casos dengue], CALCULATE(\[Casos dengue], ALL(dim\_ubicacion)))` | \[completar] | La columna de participación suma 100 % en el total | Total de la matriz = 100 % |

| Casos dengue por provincia (barras, pregunta 1) | dw.fact\_casos, dim\_ubicacion | `CasosDengue2024` agrupado por provincia | \[completar] | Trujillo = 35,203 y La Libertad = 49,931 con año 2024 | Matriz con drill-down |

| Casos dengue por grupo etario (barras, pregunta 2) | dw.fact\_casos, dim\_demografia | `CasosDengue2024` agrupado por grupo\_etario | \[completar] | Los cinco grupos suman 271,531; `<1` y `SIN DATO` no tienen casos de dengue en 2024 | sql\_03\_control\_grupo\_etario.sql |

| PromedioSemanal (tarjeta) | dw.fact\_casos, dim\_tiempo | `DIVIDE(CALCULATE(SUM(fact\_casos\[casos]), dim\_enfermedad\[origen] = "DENGUE"), DISTINCTCOUNT(dim\_tiempo\[semana]))` | \[completar] | Usa solo DENGUE para ser comparable con CasosDengue2024 | Revisar que la fórmula tenga el filtro de origen |



\## Reglas de calidad de los datos

\- \*\*Completitud:\*\* el ETL codifica los casos con sexo desconocido como "D" y los casos sin edad como "SIN DATO". En la carga de referencia (1,205,336 casos) no hubo casos de ninguno de los dos tipos. Ver sql\_04\_calidad\_dw.sql.

\- \*\*Consistencia:\*\* la suma de `fact\_casos` debe ser igual a la suma de `dbo.caso\_eq` (diferencia 0).

\- \*\*Unicidad:\*\* no debe haber combinaciones repetidas de claves en `fact\_casos`.

\- \*\*Rangos:\*\* semana entre 1 y 53; edad entre 0 y 120 (validado antes de la carga).



\## Trazabilidad

Cada cifra del dashboard sale de la cadena: MINSA (datosabiertos.gob.pe) → `vigilancia` → `dbo.caso\_eq` → `02\_etl.py` → `dw.fact\_casos` → medidas DAX de `bi\_dashboard\_dengue.pbix`. El log de cada carga queda en `log\_etl.csv`.



\## Limitaciones conocidas

\- El campo `edad` mezcla años, meses y días según `tipo\_edad`. El ETL no convierte unidades, por lo que los grupos de menores de un año están distorsionados.

\- Vacunación no se incluye como KPI: el dataset no tiene datos de vacunación.

