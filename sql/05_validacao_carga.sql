-- Validação da carga. Execute depois do pacote SSIS. Somente leitura.
USE DW_AT_DESTINO;
GO

-- 1. Total de linhas por tabela (na primeira carga: 18.484, 606, 2.191 e 60.393).
SELECT 'DimCliente' AS Tabela, COUNT(*) AS Linhas FROM dbo.DimCliente
UNION ALL SELECT 'DimProduto', COUNT(*) FROM dbo.DimProduto
UNION ALL SELECT 'DimTempo',   COUNT(*) FROM dbo.DimTempo
UNION ALL SELECT 'FatoVenda',  COUNT(*) FROM dbo.FatoVenda;

-- 2. A fato deve ter o mesmo número de linhas da origem.
SELECT
    (SELECT COUNT(*) FROM DW_AT_ORIGEM_STAGE.dbo.Vendas) AS LinhasOrigem,
    (SELECT COUNT(*) FROM dbo.FatoVenda)                 AS LinhasDestino;

-- 3. Nenhuma venda pode ficar sem dimensão (esperado: 0).
SELECT COUNT(*) AS RegistrosComChaveNula
FROM dbo.FatoVenda
WHERE DimCliente_FK IS NULL
   OR DimProduto_FK IS NULL
   OR DimTempo_FK IS NULL;

-- 4. Clientes ativos e versões expiradas.
SELECT
    COUNT(*) AS Total,
    SUM(CASE WHEN Ativo = 'True'  THEN 1 ELSE 0 END) AS Ativos,
    SUM(CASE WHEN Ativo = 'False' THEN 1 ELSE 0 END) AS Expirados
FROM dbo.DimCliente;

-- 5. Cada produto só pode ter uma versão vigente (esperado: nenhuma linha).
SELECT Produto_pk_Origem, COUNT(*) AS VersoesVigentes
FROM dbo.DimProduto
WHERE Data_FIM IS NULL
GROUP BY Produto_pk_Origem
HAVING COUNT(*) > 1;

-- 6. Cada data só pode aparecer uma vez (esperado: nenhuma linha).
SELECT DimTempo_pk_Origem, COUNT(*) AS Quantidade
FROM dbo.DimTempo
GROUP BY DimTempo_pk_Origem
HAVING COUNT(*) > 1;

-- 7. Confirma que a fato é uma tabela temporal.
SELECT name AS Tabela, temporal_type_desc AS Tipo
FROM sys.tables
WHERE name LIKE 'FatoVenda%';
GO
