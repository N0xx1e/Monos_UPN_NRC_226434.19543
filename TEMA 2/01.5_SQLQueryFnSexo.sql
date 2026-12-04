USE DataSaludPeru;
GO
CREATE OR ALTER FUNCTION dbo.fn_sexo (@s NVARCHAR(500))
RETURNS CHAR(1) AS
BEGIN
  RETURN CASE UPPER(LTRIM(RTRIM(@s)))
    WHEN 'M' THEN 'M' WHEN 'MASCULINO' THEN 'M'
    WHEN 'F' THEN 'F' WHEN 'FEMENINO' THEN 'F'
    ELSE NULL END;
END;
GO
-- Prueba (esta es la salida que debes capturar)
SELECT v.entrada, dbo.fn_sexo(v.entrada) AS resultado
FROM (VALUES (N'M'), (N'masculino'), (N' F '), (N'FEMENINO'),
             (N'X'), (N''), (NULL)) AS v(entrada);
GO