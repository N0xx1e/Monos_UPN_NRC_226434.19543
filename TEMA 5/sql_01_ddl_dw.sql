USE DataSalud;
GO
IF SCHEMA_ID('dw') IS NULL EXEC('CREATE SCHEMA dw');
GO
IF OBJECT_ID('dw.fact_casos') IS NOT NULL DROP TABLE dw.fact_casos;
IF OBJECT_ID('dw.dim_tiempo') IS NOT NULL DROP TABLE dw.dim_tiempo;
IF OBJECT_ID('dw.dim_ubicacion') IS NOT NULL DROP TABLE dw.dim_ubicacion;
IF OBJECT_ID('dw.dim_enfermedad') IS NOT NULL DROP TABLE dw.dim_enfermedad;
IF OBJECT_ID('dw.dim_demografia') IS NOT NULL DROP TABLE dw.dim_demografia;
GO
CREATE TABLE dw.dim_tiempo (
    sk_tiempo INT IDENTITY PRIMARY KEY,
    ano SMALLINT NOT NULL,
    semana TINYINT NOT NULL,
    CONSTRAINT uq_tiempo UNIQUE (ano, semana)
);
CREATE TABLE dw.dim_ubicacion (
    sk_ubicacion INT IDENTITY PRIMARY KEY,
    departamento VARCHAR(100) NOT NULL,
    provincia VARCHAR(100) NOT NULL,
    distrito VARCHAR(100) NOT NULL,
    CONSTRAINT uq_ubicacion UNIQUE (departamento, provincia, distrito)
);
CREATE TABLE dw.dim_enfermedad (
    sk_enfermedad INT IDENTITY PRIMARY KEY,
    origen VARCHAR(10) NOT NULL,
    enfermedad VARCHAR(150) NOT NULL,
    CONSTRAINT uq_enfermedad UNIQUE (enfermedad)
);
CREATE TABLE dw.dim_demografia (
    sk_demografia INT IDENTITY PRIMARY KEY,
    sexo CHAR(1) NOT NULL,
    grupo_etario VARCHAR(10) NOT NULL,
    CONSTRAINT uq_demografia UNIQUE (sexo, grupo_etario)
);
CREATE TABLE dw.fact_casos (
    sk_fact INT IDENTITY PRIMARY KEY,
    sk_tiempo INT NOT NULL REFERENCES dw.dim_tiempo(sk_tiempo),
    sk_ubicacion INT NOT NULL REFERENCES dw.dim_ubicacion(sk_ubicacion),
    sk_enfermedad INT NOT NULL REFERENCES dw.dim_enfermedad(sk_enfermedad),
    sk_demografia INT NOT NULL REFERENCES dw.dim_demografia(sk_demografia),
    casos INT NOT NULL
);
GO