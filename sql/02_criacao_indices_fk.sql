--CRIAÇÃO DOS ÍNDICES:
USE DW_AT_DESTINO;
GO

CREATE NONCLUSTERED INDEX IX_FatoVenda_DimClienteFK
ON dbo.FatoVenda (DimCliente_FK);
GO

CREATE NONCLUSTERED INDEX IX_FatoVenda_DimProdutoFK
ON dbo.FatoVenda (DimProduto_FK);
GO

CREATE NONCLUSTERED INDEX IX_FatoVenda_DimTempoFK
ON dbo.FatoVenda (DimTempo_FK);
GO

USE DW_AT_DESTINO;
GO

-- VALIDAÇÃO DOS ÍNDICES:
SELECT
    i.name AS IndexName,
    i.type_desc AS IndexType,
    c.name AS ColumnName
FROM sys.indexes AS i
INNER JOIN sys.index_columns AS ic
    ON i.object_id = ic.object_id
   AND i.index_id = ic.index_id
INNER JOIN sys.columns AS c
    ON ic.object_id = c.object_id
   AND ic.column_id = c.column_id
WHERE i.object_id = OBJECT_ID('dbo.FatoVenda')
ORDER BY i.name, c.column_id;
GO