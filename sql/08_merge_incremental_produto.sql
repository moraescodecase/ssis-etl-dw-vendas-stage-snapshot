-- Carga incremental de produtos com MERGE, como alternativa ao fluxo do SSIS.
-- Atenção: quando o nome muda, o MERGE sobrescreve a versão vigente (SCD tipo 1).
-- O histórico completo (SCD tipo 2) é feito pelo pacote do SSIS.

-- 1. Produtos novos na origem, para o teste. Só insere os que ainda não existem.
USE DW_AT_ORIGEM_STAGE;
GO
INSERT INTO dbo.Produto
    (DimProduto_ID, DimProduto_APP, Produto, SubCategoria_ID, SubCategoria,
     Categoria_ID, Categoria, Cor, Preco, Modelo, Status)
SELECT novo.*
FROM (VALUES
    (997, N'XX-X19X-44',  N'Road-750 Black, 44', 2, N'Road Bikes', 1, N'Bikes', N'Black', 539.99, N'Road-750', N'Current'),
    (998, N'XX-X19X-48',  N'Road-750 Black, 48', 2, N'Road Bikes', 1, N'Bikes', N'Black', 539.99, N'Road-750', N'Current'),
    (999, N'XX-X19BX-52', N'Road-750 Black, 52', 2, N'Road Bikes', 1, N'Bikes', N'Black', 539.99, N'Road-750', N'Current')
) AS novo (DimProduto_ID, DimProduto_APP, Produto, SubCategoria_ID, SubCategoria,
           Categoria_ID, Categoria, Cor, Preco, Modelo, Status)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Produto AS p WHERE p.DimProduto_ID = novo.DimProduto_ID);
GO

-- 2. Atualiza os produtos alterados e insere os novos. OUTPUT mostra o que foi feito.
USE DW_AT_DESTINO;
GO
MERGE dbo.DimProduto AS destino
USING (SELECT DimProduto_ID, Produto FROM DW_AT_ORIGEM_STAGE.dbo.Produto) AS origem
   ON destino.Produto_pk_Origem = origem.DimProduto_ID
  AND destino.Data_FIM IS NULL
WHEN MATCHED AND ISNULL(destino.Produto, '') <> ISNULL(origem.Produto, '') THEN
    UPDATE SET destino.Produto = origem.Produto
WHEN NOT MATCHED BY TARGET THEN
    INSERT (Produto_pk_Origem, Produto, Data_INI, Data_FIM)
    VALUES (origem.DimProduto_ID, origem.Produto, GETDATE(), NULL)
OUTPUT
    $action                    AS Acao,
    inserted.DimProduto_PK     AS Chave,
    inserted.Produto_pk_Origem AS ProdutoOrigem,
    inserted.Produto           AS Produto;
GO
