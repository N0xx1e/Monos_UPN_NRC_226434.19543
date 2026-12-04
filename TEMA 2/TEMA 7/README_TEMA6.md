# Tema 6: Big Data con PySpark vs SQL Server (Informe 1.7 y 1.8)

Procesamiento del dataset de vigilancia del MINSA (dengue y zoonosis, 2000–2025; 1,205,355 registros) con PySpark, y comparación de tiempos y escalabilidad frente a SQL Server.

## Contenido
- `Notebook_PySpark_MINSA.ipynb`: código documentado. Usa **DataFrames, SparkSQL y RDDs** (el requisito pide al menos 2).
- `tabla_tiempos_sqlserver_vs_spark.csv`: tabla comparativa de tiempos (generada por el notebook, sección 4.3).
- `tabla_escalabilidad.csv`: escalabilidad ×1 a ×40 (sección 5).
- `sqlserver_benchmark.sql`: mide Q1, Q2 y Q3 en SQL Server (5 corridas, mediana) y la escalabilidad (parte B).
- `00_crear_caso_eq.sql`: crea `DataSalud.dbo.caso_eq` (921,941 filas) con controles de totales.

## Entorno
| Parámetro | Spark | SQL Server |
|---|---|---|
| Máquina | ⟨completar: CPU, núcleos, RAM, SO⟩ | ⟨la misma máquina⟩ |
| Versión | Spark 4.3, Python 3.12, `local[*]` | SQL Server 2025 RC1 (17.0.925.4) |

> Los tiempos de SQL Server se midieron con `sqlserver_benchmark.sql` (PARTE A y B). Los tiempos de Spark guardados en el notebook salieron de una corrida de referencia con **1 núcleo**. Para el informe final, reejecutar el notebook en Colab/Docker/laptop y medir SQL Server **en esa misma máquina**.

## Consultas
| ID | Consulta | Naturaleza |
|---|---|---|
| Q1 | Casos de dengue en La Libertad 2024 por provincia | filtro selectivo + agregación |
| Q2 | Casos por departamento y año | agregación sobre toda la tabla |
| Q3 | Estadística de la edad (n, media, desv., mín, máx) | resumen de 1.2 M de filas |

Verificación de resultados idénticos en Spark: 921,941 filas; 1,065,262 casos de dengue; 140,074 de zoonosis; 49,931 en Q1; Q3 con n = 1,205,336, media 30.58, desv. 18.90, rango 0–117.

## [1.7] Tabla comparativa de tiempos (mediana de 5 corridas, ms)

| Consulta | SQL Server | Spark · CSV | Spark · Parquet | Spark · memoria (DF) | Spark · SQL | Spark · RDD |
|---|---|---|---|---|---|---|
| Q1 | **106** | 1,282 | 425 | 446 | 426 | n/a |
| Q2 | **327** | 2,228 | 486 | 531 | 442 | 4,885 |
| Q3 | 259 | n/a | n/a | **169** | **138** | 5,894 |

Costos de preparación en Spark (únicos): lectura inicial 6.5 s, construcción de `caso_eq` 20.6 s, escritura Parquet 3.4 s. Tamaño: 131 MB en CSV frente a 4.2 MB en Parquet.

## [1.8] Escalabilidad (Q2 sobre réplicas de `caso_eq`)

| Volumen | Filas | Spark (Parquet) | pandas | SQL Server | Throughput Spark |
|---|---|---|---|---|---|
| ×1 | 0.9 M | 402 ms | 147 ms | **327 ms** | 2.3 M filas/s |
| ×5 | 4.6 M | **556 ms** | 547 ms | 1,671 ms | 8.3 M filas/s |
| ×10 | 9.2 M | **668 ms** | 835 ms | 3,546 ms | 13.8 M filas/s |
| ×20 | 18.4 M | **972 ms** | 1,718 ms | 8,243 ms | 19.0 M filas/s |
| ×40 | 36.9 M | 1,680 ms | no completó | n/a (parte B llega a ×20) | 22.0 M filas/s |

Ajuste de `spark.sql.shuffle.partitions` (Q2 sobre ×10): 1 → 537 ms; 8 → 1,004 ms; 50 → 1,693 ms; 200 (por defecto) → 4,536 ms.

## Análisis

**Eficiencia.** En Q1 (filtro selectivo), SQL Server (106 ms) fue 4.0× más rápido que Spark con Parquet (425 ms) y 12× más rápido que Spark leyendo el CSV (1,282 ms). En Q2 (agregación completa) la brecha baja a 1.5× (327 vs 486 ms) y en Q3 (estadística de la edad) Spark gana: 169 ms (DataFrame) y 138 ms (SQL) frente a 259 ms de SQL Server, es decir, 1.5–1.9× más rápido. Spark paga un costo fijo de planificación y tareas que domina cuando la consulta toca menos de un millón de filas. El formato pesó más que el motor: Parquet redujo Q1 3.0× y Q2 4.6× respecto al CSV. El RDD fue ≈ 9× más lento que el DataFrame (Q2: 4,885 vs 531 ms) porque no tiene optimizador ni formato columnar. DataFrame y SparkSQL comparten el plan de Catalyst y sus diferencias están dentro del ruido.

**Escalabilidad.** Al multiplicar el volumen ×40, el tiempo de Spark creció solo ×4.2 (402 → 1,680 ms) y su throughput subió de 2.3 a 22 M filas/s: crecimiento sublineal. Una sola máquina con pandas fue más rápida en ×1 (147 vs 402 ms), empató en ×5 y perdió desde ×10; en ×40 no completó. SQL Server midió 327 ms en ×1 y 8,243 ms en ×20: creció ≈ 25× para 20× más filas, con un throughput constante o decreciente (2.8 → 2.2 M filas/s). El cruce con Spark ocurre entre ×1 y ×5: en ×1 SQL Server es 1.2× más rápido, pero en ×5 Spark es 3.0× más rápido, en ×10 5.3× y en ×20 8.5×. Límites: SQL Server se midió sobre tablas replicadas sin índices (un índice columnstore podría mejorar su curva); la corrida de referencia de Spark usó 1 núcleo, el speed-up por núcleos o nodos no se midió, y ×5 a ×40 son réplicas sintéticas.

**Adecuación al dataset.**

| Criterio | Evidencia | ¿Justifica Big Data? |
|---|---|---|
| Volumen | 1.2 M de filas, 131 MB; cabe en la RAM de una laptop | No: en agregación completa Spark supera a SQL Server desde ≈ 4.6 M filas (×5) y a pandas desde ≈ 9 M |
| Velocidad | Carga por lotes de datos abiertos | No |
| Variedad | 15 columnas fijas, esquema tabular estable | No |
| Consultas | SQL Server: Q1 en 106 ms y Q2 en 327 ms; Spark solo gana en Q3 | No |
| Integridad | Transacciones, triggers y auditoría (Temas 1–2) | SQL Server es superior |
| Crecimiento | Cientos de miles de filas por año | Lejos del umbral de cruce medido |

**Conclusión.** Para el dataset actual, SQL Server es la herramienta adecuada: menor latencia en consultas selectivas (Q1: 106 ms frente a 425 ms), integridad transaccional y encaje con el DW del Tema 5. PySpark reproduce exactamente los mismos resultados, pero su costo fijo supera el beneficio a este tamaño. Los datos sí muestran que Spark escala mejor (en ×20 es 8.5× más rápido que SQL Server: 972 vs 8,243 ms) y pasaría a ser la opción correcta si se integraran decenas de millones de registros, fuentes pesadas (clima, satélite), streaming o modelos MLlib. Arquitectura recomendada: híbrida, con Spark + Parquet para ingesta masiva y SQL Server como capa de servicio.
