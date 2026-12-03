SET STATISTICS TIME ON;
SELECT provincia, SUM(casos) AS casos
FROM dbo.caso_eq
WHERE origen = 'DENGUE' AND departamento = 'LA LIBERTAD' AND ano = 2024
GROUP BY provincia
ORDER BY casos DESC;
SET STATISTICS TIME OFF;