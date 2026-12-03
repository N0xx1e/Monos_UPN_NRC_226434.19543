USE DataSalud;
GO
-- 1. Total de casos 2024 por origen (dengue y zoonosis).
SELECT e.origen, SUM(f.casos) AS total
FROM dw.fact_casos f
JOIN dw.dim_tiempo t ON t.sk_tiempo = f.sk_tiempo
JOIN dw.dim_enfermedad e ON e.sk_enfermedad = f.sk_enfermedad
WHERE t.ano = 2024
GROUP BY e.origen;

-- 2. Total general de casos sin filtros (control de totales).
SELECT SUM(casos) AS total FROM dw.fact_casos;

-- 3. Total por origen en todos los años.
SELECT e.origen, SUM(f.casos) AS total
FROM dw.fact_casos f
JOIN dw.dim_enfermedad e ON e.sk_enfermedad = f.sk_enfermedad
GROUP BY e.origen;