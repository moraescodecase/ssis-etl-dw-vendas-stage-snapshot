-- Teste do histórico (SCD tipo 2) com o produto 1.
-- Execute um bloco por vez: o pacote SSIS roda entre os passos 1 e 2.

-- Passo 1: altera o nome na origem.
USE DW_AT_ORIGEM_STAGE;
GO
UPDATE dbo.Produto
SET Produto = 'Adjustable Race TESTE'
WHERE DimProduto_ID = 1;
GO

-- >>> Execute o Package.dtsx no Visual Studio antes de continuar.

-- Passo 2: devem existir duas versões. A antiga com Data_FIM, a nova com Data_FIM nula.
USE DW_AT_DESTINO;
GO
SELECT DimProduto_PK, Produto_pk_Origem, Produto, Data_INI, Data_FIM
FROM dbo.DimProduto
WHERE Produto_pk_Origem = 1
ORDER BY DimProduto_PK;

-- Quantas vendas apontam para cada versão do produto.
SELECT DimProduto_FK, COUNT(*) AS Quantidade
FROM dbo.FatoVenda
WHERE DimProduto_FK IN (SELECT DimProduto_PK FROM dbo.DimProduto WHERE Produto_pk_Origem = 1)
GROUP BY DimProduto_FK;
GO

-- Passo 3: devolve o nome original na origem.
USE DW_AT_ORIGEM_STAGE;
GO
UPDATE dbo.Produto
SET Produto = 'Adjustable Race'
WHERE DimProduto_ID = 1;
GO
