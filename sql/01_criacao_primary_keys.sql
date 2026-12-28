
USE [DW_AT_DESTINO];
GO

-- Cria a Primary Key da tabela DimCliente.
-- CONSTRAINT [DimCliente_PK] nomeia essa restrição.
-- PRIMARY KEY CLUSTERED força a criação de um índice CLUSTERIZADO junto com a chave primária.
-- ([DimCliente_PK]) indica qual coluna vai ser a chave.
ALTER TABLE [dbo].[DimCliente]
ADD CONSTRAINT [DimCliente_PK] PRIMARY KEY CLUSTERED ([DimCliente_PK]);
GO

-- Tabela DimProduto.
ALTER TABLE [dbo].[DimProduto]
ADD CONSTRAINT [DimProduto_PK] PRIMARY KEY CLUSTERED ([DimProduto_PK]);
GO

-- Tabela DimTempo.
ALTER TABLE [dbo].[DimTempo]
ADD CONSTRAINT [DimTempo_PK] PRIMARY KEY CLUSTERED ([DimTempo_PK]);
GO

-- Tabela fato FatoVenda.
ALTER TABLE [dbo].[FatoVenda]
ADD CONSTRAINT [FatoVenda_PK] PRIMARY KEY CLUSTERED ([FatoVenda_PK]);
GO