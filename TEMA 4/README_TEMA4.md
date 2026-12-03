# Tema 4: Nuevos paradigmas en el manejo de datos (MongoDB)

Operaciones CRUD y agregación sobre el dataset del MINSA cargado en MongoDB, y comparación SQL vs NoSQL con medición de latencia frente a SQL Server.

## Contenido
- `nosql_mongodb_tema4_mongodb.js`: carga de la colección `vigilancia`, agregación que genera `casos_mongo`, y operaciones CRUD (insertOne, lectura, updateOne y deleteMany) con sus controles de conteo.
- `evidencia/`: capturas de las operaciones CRUD y de la medición de latencia.

## Requisitos
- MongoDB Community Server y MongoDB Compass (mongosh).
- Base `datasalud_nueva` con la colección `vigilancia` cargada (1,205,355 documentos: dengue 1,065,274 y zoonosis 140,081).
- SQL Server con la base `DataSalud` y la tabla `dbo.caso_eq` (para la medición comparativa).

## Orden de ejecución
1. Abrir mongosh y ejecutar `use datasalud_nueva`. Confirmar que el prompt diga `datasalud_nueva`.
2. Ejecutar `nosql_mongodb_tema4_mongodb.js` completo. Genera la colección `casos_mongo` (921,941 documentos).
3. Verificar el control de totales: DENGUE 1,065,262 casos y ZOONOSIS 140,074 casos.

> Nota: `$out` reemplaza `casos_mongo` en cada ejecución. El script termina borrando los registros de prueba (origen `PRUEBA`).

## Medición de latencia
Consulta de referencia: casos de DENGUE en La Libertad, 2024, agrupados por provincia. Misma consulta en ambos motores.

**MongoDB** (`executionTimeMillis`, cinco corridas):

```javascript
db.casos_mongo.explain("executionStats").aggregate([
  { $match: { origen: "DENGUE", departamento: "LA LIBERTAD", ano: 2024 } },
  { $group: { _id: "$provincia", casos: { $sum: "$casos" } } },
  { $sort: { casos: -1 } }
])
```

**SQL Server** (`elapsed time`, cinco corridas):

```sql
SET STATISTICS TIME ON;
SELECT provincia, SUM(casos) AS casos
FROM dbo.caso_eq
WHERE origen = 'DENGUE' AND departamento = 'LA LIBERTAD' AND ano = 2024
GROUP BY provincia
ORDER BY casos DESC;
SET STATISTICS TIME OFF;
```

Resultados:

| Corrida | SQL Server (ms) | MongoDB (ms) |
|---|---|---|
| 1 | 186 | 781 |
| 2 | 180 | 759 |
| 3 | 175 | 544 |
| 4 | 117 | 551 |
| 5 | 115 | 579 |
| **Mediana** | **175** | **579** |

El plan de MongoDB es COLLSCAN, con `totalDocsExamined` de 921,941 y sin índice. La variación entre corridas se atribuye al estado de la caché.

## Comparación SQL vs NoSQL

| Criterio | Peso | SQL Server | MongoDB | Puntaje (SQL / NoSQL) |
|---|---|---|---|---|
| Modelo de datos | 30 % | Esquema tipado; el dataset es tabular con 15 columnas estables | Documentos flexibles; ventaja si los campos varían por especialidad | 4/5 / 3/5 |
| Escalabilidad | 25 % | Escalado vertical; particionamiento horizontal complejo | Escalado horizontal nativo (sharding) | 3/5 / 5/5 |
| Consistencia | 25 % | ACID completo con COMMIT, ROLLBACK y SAVEPOINT | Consistencia configurable; transacciones multidocumento con costo | 5/5 / 3/5 |
| Latencia de consulta | 20 % | Mediana 175 ms | Mediana 579 ms | 5/5 / 1.5/5 |
| **Puntaje ponderado** | | **4.2** | **3.2** | |

Regla de latencia: 5/5 para el más rápido y 5 × (tiempo más rápido / tiempo propio) para el otro.

**Decisión arquitectónica:** arquitectura híbrida con SQL Server como fuente de verdad (ingesta validada, roles, auditoría, respaldo y Data Warehouse), y MongoDB como capa complementaria para registros semiestructurados. El dataset es tabular y de esquema estable, por lo que el argumento a favor de NoSQL es débil para este caso. Si el sistema se extendiera a historias clínicas con campos variables por especialidad, la balanza se inclinaría hacia NoSQL.

## Resultado esperado
11 provincias de La Libertad. Trujillo suma 35,203 casos y el total del departamento es 49,931.
