# Tema 5: Inteligencia de negocios (Data Warehouse, ETL y dashboard)

Modelo estrella Kimball sobre SQL Server, proceso ETL en Python y dashboard de dengue en Power BI para la DIRESA La Libertad.

## Contenido
- `sql_01_ddl_dw.sql`: crea el esquema `dw` con la tabla de hechos `fact_casos` y las dimensiones `dim_tiempo`, `dim_ubicacion`, `dim_enfermedad` y `dim_demografia`.
- `02_etl.py`: extrae `dbo.caso_eq`, transforma (sexo nulo a "D", grupo etario a partir de la edad en años) y carga el DW. Escribe `log_etl.csv`.
- `log_etl.csv`: registro de la última ejecución exitosa (921,941 filas extraídas y 447,714 en `fact_casos`).
- `sql_02_validacion_2024.sql`: consultas de control. El total de `fact_casos` debe ser 1,205,336 (DENGUE 1,065,262 y ZOONOSIS 140,074).
- `sql_03_control_grupo_etario.sql`: control del gráfico por grupo etario. La suma de los cinco grupos de dengue en 2024 debe ser 271,531.
- `bi_dashboard_dengue.pbix`: dashboard con la matriz por departamento, provincia y distrito (drill-down), segmentador de año, tarjetas de KPI y gráficos de las dos preguntas de negocio.
- `datasets.zip`: archivos originales de vigilancia del MINSA (dengue y zoonosis, 2000 a 2025). Fuente: https://www.datosabiertos.gob.pe/organization/minsa

## Requisitos
- SQL Server Express con la base `DataSalud`.
- Python 3.13 con `pandas`, `sqlalchemy` y `pyodbc`, y el driver ODBC de SQL Server 17.
- Power BI Desktop.

## Orden de ejecución
1. **[SSMS]** Ejecutar `sql_01_ddl_dw.sql` para crear el esquema `dw`.
2. **[PowerShell]** Ejecutar `python 02_etl.py`. Debe terminar con "Listo. Log guardado en log_etl.csv".
   - Antes, en la línea de conexión, cambiar `DESKTOP-D2BUDK9\SQLEXPRESS` por el nombre de tu instancia.
   - La tabla `dbo.caso_eq` debe existir (se crea con la consulta de medición del Tema 4).
3. **[SSMS]** Ejecutar `sql_02_validacion_2024.sql` y confirmar 1,205,336 en el total general.
4. **[SSMS]** Ejecutar `sql_03_control_grupo_etario.sql` y confirmar que la suma de grupos sea 271,531.
5. **[Power BI]** Abrir `bi_dashboard_dengue.pbix`. Si los datos no se actualizan, volver a cargar las tablas desde los CSV exportados desde `dw` (carpeta `datos_dw`), porque el archivo no los incluye.

## Notas sobre el dashboard
- El KPI `CasosDengue2024` filtra por origen DENGUE y año 2024. Con el segmentador en 2024, el total es 271,531.
- `PromedioSemanal` calcula el promedio de casos por semana epidemiológica con datos de dengue y zoonosis.
- La medida "Casos totales" (que mezclaba dengue y zoonosis) se eliminó del modelo y no se usa en ningún visual.
