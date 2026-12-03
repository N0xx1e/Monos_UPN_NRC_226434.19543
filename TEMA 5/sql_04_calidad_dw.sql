SELECT
    (SELECT SUM(casos) FROM dw.fact_casos) AS total_dw,
    (SELECT SUM(casos) FROM dbo.caso_eq)   AS total_fuente,
    (SELECT SUM(casos) FROM dw.fact_casos) - (SELECT SUM(casos) FROM dbo.caso_eq) AS diferencia;
SELECT COUNT(*) - COUNT(DISTINCT CONCAT(sk_tiempo, '|', sk_ubicacion, '|', sk_enfermedad, '|', sk_demografia)) AS filas_repetidas
FROM dw.fact_casos;
SELECT
    SUM(CASE WHEN d.grupo_etario = 'SIN DATO' THEN f.casos ELSE 0 END) AS casos_sin_edad,
    SUM(CASE WHEN d.sexo = 'D' THEN f.casos ELSE 0 END)                AS casos_sexo_desconocido,
    SUM(f.casos)                                                       AS total
FROM dw.fact_casos f
JOIN dw.dim_demografia d ON d.sk_demografia = f.sk_demografia;
SELECT COUNT(*) AS semanas_fuera_rango
FROM dw.dim_tiempo
WHERE semana NOT BETWEEN 1 AND 53;
SELECT 'fact_casos' AS tabla, COUNT(*) AS filas FROM dw.fact_casos
UNION ALL SELECT 'dim_tiempo', COUNT(*) FROM dw.dim_tiempo
UNION ALL SELECT 'dim_ubicacion', COUNT(*) FROM dw.dim_ubicacion
UNION ALL SELECT 'dim_enfermedad', COUNT(*) FROM dw.dim_enfermedad
UNION ALL SELECT 'dim_demografia', COUNT(*) FROM dw.dim_demografia;