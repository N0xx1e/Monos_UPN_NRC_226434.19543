SELECT d.grupo_etario, SUM(f.casos) AS total
FROM dw.fact_casos f
JOIN dw.dim_demografia d ON d.sk_demografia = f.sk_demografia
JOIN dw.dim_tiempo t ON t.sk_tiempo = f.sk_tiempo
JOIN dw.dim_enfermedad e ON e.sk_enfermedad = f.sk_enfermedad
WHERE t.ano = 2024 AND e.origen = 'DENGUE'
GROUP BY d.grupo_etario;