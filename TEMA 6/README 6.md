# Paso 6: Dashboard BI, KPIs y análisis OLAP

## Estructura
- `bi_dashboard_dengue.pbix`: dashboard de Power BI con tres KPI, matriz de drill-down (departamento → provincia → distrito), segmentador de año y gráficos de las preguntas de negocio.
- `metadatos_kpis.md`: documento de metadatos y gobernanza. Para cada KPI indica fuente, fórmula, responsable y criterio de calidad.
- `sql_03_control_grupo_etario.sql`: control del gráfico por grupo etario (la suma debe ser 271,531).
- `sql_04_calidad_dw.sql`: controles de consistencia, unicidad, completitud, rangos y trazabilidad del Data Warehouse.

## Herramientas requeridas
- Power BI Desktop (gratuito).
- SQL Server Express y SQL Server Management Studio (gratuitos).
- Datos de partida: base `DataSalud` con el esquema `dw` cargado en el Paso 5.

No se usaron alternativas fuera de la lista del desafío.

## Instrucciones de ejecución
1. **[SSMS]** Ejecutar `sql_04_calidad_dw.sql`. Resultados esperados: diferencia 0, filas repetidas 0, semanas fuera de rango 0 y 447,714 filas en `fact_casos`.
2. **[SSMS]** Ejecutar `sql_03_control_grupo_etario.sql`. La suma de los cinco grupos debe ser 271,531.
3. **[Power BI]** Abrir `bi_dashboard_dengue.pbix`. Con el segmentador en 2024, la tarjeta CasosDengue2024 debe mostrar 271,531.
4. Revisar `metadatos_kpis.md` para confirmar que cada medida tiene la fórmula y el filtro de origen indicados.

Si el `.pbix` no muestra datos al abrirlo, vuelve a cargar las tablas `dw` desde los CSV de la carpeta `datos_dw`, porque el archivo no los incluye.
