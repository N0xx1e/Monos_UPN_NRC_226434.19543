USE DataSalud;
GO
IF OBJECT_ID('dbo.caso_eq', 'U') IS NULL
BEGIN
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
END
GO
