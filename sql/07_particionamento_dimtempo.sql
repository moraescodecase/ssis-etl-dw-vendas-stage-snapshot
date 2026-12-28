-- Particiona a DimTempo por ano. Execução única, depois do script 01 (chaves primárias).
USE DW_AT_DESTINO;
GO

-- RANGE LEFT: cada limite fica na faixa da esquerda.
-- Partição 1: até 2006 | 2: 2007 | 3: 2008 | 4: 2009 em diante.
CREATE PARTITION FUNCTION PF_DimTempo_Ano (int)
AS RANGE LEFT FOR VALUES (2006, 2007, 2008);
GO

-- O banco só tem o filegroup PRIMARY, então as quatro faixas ficam nele.
-- A divisão é lógica. Para separar em disco, crie outros filegroups e liste-os aqui.
CREATE PARTITION SCHEME PS_DimTempo_Ano
AS PARTITION PF_DimTempo_Ano
ALL TO ([PRIMARY]);
GO

-- A chave primária precisa incluir a coluna de partição.
ALTER TABLE dbo.DimTempo
DROP CONSTRAINT DimTempo_PK;
GO

ALTER TABLE dbo.DimTempo
ADD CONSTRAINT PK_DimTempo PRIMARY KEY CLUSTERED (DimTempo_PK, Ano)
ON PS_DimTempo_Ano (Ano);
GO

-- Linhas por partição (esperado: 730, 365, 366 e 730).
SELECT p.partition_number AS Particao, p.rows AS Linhas
FROM sys.partitions AS p
WHERE p.object_id = OBJECT_ID('dbo.DimTempo')
  AND p.index_id = 1
ORDER BY p.partition_number;
GO
