/* =====================================================================
   SCRIPT   : sqlserver_benchmark.sql   (versión 2)
   OBJETIVO : medir en SQL Server las MISMAS consultas Q1, Q2 y Q3 del notebook
              Notebook_PySpark_MINSA.ipynb (Informe 1.7 / 1.8), con 5 corridas cada una y
              la mediana ya calculada.
   REQUIERE : base DataSalud con la tabla dbo.caso_eq (921,941 filas; Tema 4 / ETL del Tema 5).
              Si su base se llama distinto, use Ctrl+H y reemplace  DataSalud  por su nombre.
   DISEÑO   : * Los nombres van calificados (DataSalud.dbo.caso_eq), así que funciona estando
                conectado a cualquier base (master, etc.).
              * Las consultas se ejecutan como SQL dinámico: IntelliSense no las valida y no
                aparecen subrayados rojos ni la lista de "Nombre de objeto no válido".
              * Cada corrida se cronometra con SYSDATETIME() (reloj de pared, en ms); la 1.ª es la
                corrida "en frío", igual que en el Tema 4. Incluye insertar el resultado (11 a ~700
                filas) en una tabla temporal, costo despreciable.
   USO      : 1) Ejecute la PARTE 0.  2) Ejecute la PARTE A completa (F5) y copie la tabla final.
              3) Pegue las corridas en SQLSERVER_MS del notebook (sección 4.2).
              4) (Opcional) PARTE B: escalabilidad x1, x5, x10, x20 -> SQLSERVER_ESC_MS.
   REFERENCIA: Q1 debe sumar 49 931 casos; Q3 debe dar n = 1 205 336, media ~30.6, desv ~18.9.
   NOTA     : mida Spark y SQL Server en la MISMA máquina para que la comparación sea justa.
   ===================================================================== */
SET NOCOUNT ON;
GO

/* ===================== PARTE 0 · Diagnóstico ===================== */
SELECT @@VERSION AS version_sql_server;

-- ¿En qué base(s) existe dbo.caso_eq? Esperado: DataSalud con 921941 filas.
EXEC sp_MSforeachdb N'USE [?]; IF OBJECT_ID(N''dbo.caso_eq'', N''U'') IS NOT NULL
    SELECT DB_NAME() AS base_con_caso_eq, COUNT(*) AS filas FROM dbo.caso_eq;';
GO
/* Si no aparece ninguna fila: la tabla no está creada en este servidor. Créela con
   TEMA 4/Medicion_Latencia_Crea_Caso.sql (necesita dbo.vigilancia con los dos CSV cargados). */


/* ===================== PARTE A · Q1, Q2, Q3 (5 corridas cada una) ===================== */
IF OBJECT_ID(N'DataSalud.dbo.caso_eq', N'U') IS NULL
BEGIN
    RAISERROR(N'No existe DataSalud.dbo.caso_eq. Revise la PARTE 0 o el nombre de la base.', 16, 1);
    RETURN;
END;

DECLARE @n INT = 5;                                   -- corridas por consulta
DECLARE @r TABLE (q CHAR(2) NOT NULL, corrida INT NOT NULL, ms DECIMAL(12,2) NOT NULL);
DECLARE @i INT, @t0 DATETIME2(7);

DECLARE @q1 NVARCHAR(MAX) = N'
    SELECT provincia, SUM(casos) AS casos
    FROM DataSalud.dbo.caso_eq
    WHERE origen = ''DENGUE'' AND departamento = ''LA LIBERTAD'' AND ano = 2024
    GROUP BY provincia
    ORDER BY casos DESC';

DECLARE @q2 NVARCHAR(MAX) = N'
    SELECT departamento, ano, SUM(casos) AS casos
    FROM DataSalud.dbo.caso_eq
    GROUP BY departamento, ano
    ORDER BY departamento, ano';

-- Q3: estadística de la edad; cada fila de caso_eq representa "casos" filas originales,
--     por eso se pondera (mismo resultado que sobre las 1,205,336 filas válidas).
DECLARE @q3 NVARCHAR(MAX) = N'
    WITH t AS (
        SELECT SUM(CAST(casos AS FLOAT))                 AS n,
               SUM(CAST(casos AS FLOAT) * edad)          AS s1,
               SUM(CAST(casos AS FLOAT) * edad * edad)   AS s2,
               MIN(edad) AS minimo, MAX(edad) AS maximo
        FROM DataSalud.dbo.caso_eq)
    SELECT CAST(n AS BIGINT) AS n, s1 / n AS media,
           SQRT((s2 - s1 * s1 / n) / (n - 1)) AS desv_est, minimo, maximo
    FROM t';

CREATE TABLE #s1 (provincia NVARCHAR(200), casos BIGINT);
CREATE TABLE #s2 (departamento NVARCHAR(200), ano INT, casos BIGINT);
CREATE TABLE #s3 (n BIGINT, media FLOAT, desv_est FLOAT, minimo FLOAT, maximo FLOAT);

SET @i = 1;
WHILE @i <= @n
BEGIN
    TRUNCATE TABLE #s1; SET @t0 = SYSDATETIME();
    INSERT INTO #s1 EXEC sys.sp_executesql @q1;
    INSERT INTO @r VALUES ('Q1', @i, DATEDIFF_BIG(MICROSECOND, @t0, SYSDATETIME()) / 1000.0);
    SET @i += 1;
END;

SET @i = 1;
WHILE @i <= @n
BEGIN
    TRUNCATE TABLE #s2; SET @t0 = SYSDATETIME();
    INSERT INTO #s2 EXEC sys.sp_executesql @q2;
    INSERT INTO @r VALUES ('Q2', @i, DATEDIFF_BIG(MICROSECOND, @t0, SYSDATETIME()) / 1000.0);
    SET @i += 1;
END;

SET @i = 1;
WHILE @i <= @n
BEGIN
    TRUNCATE TABLE #s3; SET @t0 = SYSDATETIME();
    INSERT INTO #s3 EXEC sys.sp_executesql @q3;
    INSERT INTO @r VALUES ('Q3', @i, DATEDIFF_BIG(MICROSECOND, @t0, SYSDATETIME()) / 1000.0);
    SET @i += 1;
END;

-- Verificación de resultados (deben coincidir con Spark)
SELECT 'Q1 total (esperado 49931)' AS control, SUM(casos) AS valor FROM #s1
UNION ALL SELECT 'Q2 filas (departamento x año)', COUNT(*) FROM #s2
UNION ALL SELECT 'Q3 n (esperado 1205336)', n FROM #s3;
SELECT * FROM #s3;                                    -- n, media, desv_est, mínimo, máximo

-- TABLA FINAL: copie estas filas a SQLSERVER_MS del notebook (C1..C5 en ms; mediana en ms)
;WITH m AS (
    SELECT DISTINCT q, PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY ms) OVER (PARTITION BY q) AS mediana_ms
    FROM @r)
SELECT r.q AS consulta,
       MAX(CASE WHEN corrida = 1 THEN ms END) AS C1_ms,
       MAX(CASE WHEN corrida = 2 THEN ms END) AS C2_ms,
       MAX(CASE WHEN corrida = 3 THEN ms END) AS C3_ms,
       MAX(CASE WHEN corrida = 4 THEN ms END) AS C4_ms,
       MAX(CASE WHEN corrida = 5 THEN ms END) AS C5_ms,
       MAX(m.mediana_ms)                      AS mediana_ms
FROM @r r JOIN m ON m.q = r.q
GROUP BY r.q ORDER BY r.q;

DROP TABLE #s1, #s2, #s3;
GO
/* Variante "en frío" (solo en entorno de PRUEBAS): ejecute antes de la PARTE A
   DBCC DROPCLEANBUFFERS; DBCC FREEPROCCACHE;                                                  */


/* ===================== PARTE B · Escalabilidad (opcional) =====================
   Replica DataSalud.dbo.caso_eq k veces en tablas dbo.caso_eq_xK y mide Q2 (3 corridas).
   Espacio: x20 ~ 18.4 M de filas; verifique el límite de 10 GB de SQL Server Express.
   Tarda varios minutos (crea las tablas).                                                    */
IF OBJECT_ID(N'DataSalud.dbo.caso_eq', N'U') IS NULL
BEGIN
    RAISERROR(N'No existe DataSalud.dbo.caso_eq.', 16, 1);
    RETURN;
END;

DECLARE @res TABLE (factor NVARCHAR(10), filas BIGINT, corrida INT, ms DECIMAL(12,2));
DECLARE @k INT, @j INT, @sql NVARCHAR(MAX), @tab NVARCHAR(128), @t1 DATETIME2(7), @filas BIGINT;
CREATE TABLE #sb (departamento NVARCHAR(200), ano INT, casos BIGINT);

DECLARE fac CURSOR LOCAL FAST_FORWARD FOR SELECT v FROM (VALUES (1),(5),(10),(20)) f(v);
OPEN fac; FETCH NEXT FROM fac INTO @k;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @tab = N'DataSalud.dbo.caso_eq_x' + CAST(@k AS NVARCHAR(5));
    SET @sql = N'IF OBJECT_ID(N''' + @tab + N''', N''U'') IS NOT NULL DROP TABLE ' + @tab + N';
        SELECT c.origen, c.departamento, c.provincia, c.distrito, c.enfermedad, c.ano, c.semana, c.edad, c.sexo, c.casos
        INTO ' + @tab + N'
        FROM DataSalud.dbo.caso_eq c
        CROSS JOIN (SELECT TOP (' + CAST(@k AS NVARCHAR(5)) + N') 1 AS n
                    FROM sys.all_objects a CROSS JOIN sys.all_objects b) r;';
    EXEC sys.sp_executesql @sql;

    SET @sql = N'SELECT @f = COUNT_BIG(*) FROM ' + @tab;
    EXEC sys.sp_executesql @sql, N'@f BIGINT OUTPUT', @f = @filas OUTPUT;

    SET @sql = N'SELECT departamento, ano, SUM(casos) AS casos FROM ' + @tab + N'
                 GROUP BY departamento, ano ORDER BY departamento, ano';
    SET @j = 1;
    WHILE @j <= 3
    BEGIN
        TRUNCATE TABLE #sb; SET @t1 = SYSDATETIME();
        INSERT INTO #sb EXEC sys.sp_executesql @sql;
        INSERT INTO @res VALUES (N'×' + CAST(@k AS NVARCHAR(5)), @filas, @j,
                                 DATEDIFF_BIG(MICROSECOND, @t1, SYSDATETIME()) / 1000.0);
        SET @j += 1;
    END;
    FETCH NEXT FROM fac INTO @k;
END;
CLOSE fac; DEALLOCATE fac;

-- Pegue las medianas en SQLSERVER_ESC_MS del notebook, p. ej. {"×1": 180, "×5": 650, ...}
SELECT DISTINCT factor, filas,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY ms) OVER (PARTITION BY factor) AS mediana_ms
FROM @res ORDER BY filas;

DROP TABLE #sb;
GO
/* Limpieza al terminar:
   DROP TABLE DataSalud.dbo.caso_eq_x1, DataSalud.dbo.caso_eq_x5, DataSalud.dbo.caso_eq_x10, DataSalud.dbo.caso_eq_x20;  */
