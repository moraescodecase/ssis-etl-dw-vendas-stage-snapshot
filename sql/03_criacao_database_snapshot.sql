
USE [DW_AT_DESTINO];
GO

-- Cria um novo banco especial do tipo Snapshot:
CREATE DATABASE DW_AT_DESTINO_SNAPSHOT ON
(
    NAME = 'DW_AT_DESTINO',
    FILENAME = 'C:\MSSQL_Data\DW_AT_DESTINO_SNAPSHOT.ss'
)
-- AS SNAPSHOT OF indica de qual banco este Snapshot está sendo criado:
AS SNAPSHOT OF DW_AT_DESTINO;
GO