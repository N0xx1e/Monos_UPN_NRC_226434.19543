
SET NOCOUNT ON;
GO
IF DB_ID(N'DataSalud') IS NULL CREATE DATABASE DataSalud;
GO
USE DataSalud;
GO


DROP TABLE IF EXISTS dbo.tmp_dengue;
DROP TABLE IF EXISTS dbo.tmp_zoon;
CREATE TABLE dbo.tmp_dengue (departamento NVARCHAR(200), provincia NVARCHAR(200), distrito NVARCHAR(200),
    localidad NVARCHAR(200), enfermedad NVARCHAR(200), ano NVARCHAR(50), semana NVARCHAR(50),
    diagnostic NVARCHAR(50), tipo_dx NVARCHAR(50), diresa NVARCHAR(50), ubigeo NVARCHAR(50),
    localcod NVARCHAR(50), edad NVARCHAR(50), tipo_edad NVARCHAR(50), sexo NVARCHAR(50));
SELECT * INTO dbo.tmp_zoon FROM dbo.tmp_dengue WHERE 1 = 0;
GO


BULK INSERT dbo.tmp_dengue
FROM 'C:\datos_minsa\datos_abiertos_vigilancia_dengue_2000_2025_0.csv'
WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIRSTROW = 2, CODEPAGE = '65001',
      FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);

BULK INSERT dbo.tmp_zoon
FROM 'C:\datos_minsa\datos_abiertos_vigilancia_zoonosis_2000_2025_0.csv'
WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIRSTROW = 2, CODEPAGE = '65001',
      FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);

SELECT 'tmp_dengue (esperado 1065274)' AS control, COUNT(*) AS filas FROM dbo.tmp_dengue
UNION ALL SELECT 'tmp_zoon (esperado 140081)', COUNT(*) FROM dbo.tmp_zoon;
GO

DROP TABLE IF EXISTS dbo.vigilancia;
SELECT departamento, provincia, distrito, localidad, enfermedad,
       TRY_CAST(NULLIF(LTRIM(RTRIM(ano)),    '') AS INT) AS ano,
       TRY_CAST(NULLIF(LTRIM(RTRIM(semana)), '') AS INT) AS semana,
       diagnostic, tipo_dx, diresa, ubigeo, localcod,
       TRY_CAST(NULLIF(LTRIM(RTRIM(edad)),   '') AS INT) AS edad,
       tipo_edad,
       LTRIM(RTRIM(REPLACE(sexo, CHAR(13), ''))) AS sexo
INTO dbo.vigilancia
FROM (SELECT * FROM dbo.tmp_dengue UNION ALL SELECT * FROM dbo.tmp_zoon) t;

SELECT 'vigilancia (esperado 1205355)' AS control, COUNT(*) AS filas FROM dbo.vigilancia;
GO


DROP TABLE IF EXISTS dbo.caso_eq;
SELECT origen, departamento, provincia, distrito, enfermedad, ano, semana, edad, sexo,
       COUNT(*) AS casos
INTO dbo.caso_eq
FROM (
    SELECT CASE WHEN enfermedad LIKE 'DENGUE%' THEN 'DENGUE' ELSE 'ZOONOSIS' END AS origen,
           departamento, provincia, distrito, enfermedad, ano, semana, edad, sexo
    FROM dbo.vigilancia
    WHERE ano BETWEEN 2000 AND 2026 AND semana BETWEEN 1 AND 53 AND edad BETWEEN 0 AND 120
) t
GROUP BY origen, departamento, provincia, distrito, enfermedad, ano, semana, edad, sexo;
GO

SELECT 'caso_eq filas (esperado 921941)' AS control, COUNT(*) AS valor FROM dbo.caso_eq
UNION ALL SELECT 'DENGUE casos (esperado 1065262)',   SUM(casos) FROM dbo.caso_eq WHERE origen = 'DENGUE'
UNION ALL SELECT 'ZOONOSIS casos (esperado 140074)',  SUM(casos) FROM dbo.caso_eq WHERE origen = 'ZOONOSIS'
UNION ALL SELECT 'Q1 La Libertad 2024 (esperado 49931)', SUM(casos) FROM dbo.caso_eq
          WHERE origen = 'DENGUE' AND departamento = 'LA LIBERTAD' AND ano = 2024;

DROP TABLE IF EXISTS dbo.tmp_dengue;
DROP TABLE IF EXISTS dbo.tmp_zoon;
GO
