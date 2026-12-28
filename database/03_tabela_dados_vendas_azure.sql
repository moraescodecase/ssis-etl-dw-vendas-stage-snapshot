/****** Object:  Table [dbo].[dados_vendas]    Script Date: 18/03/2025 12:54:41 ******/
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[dados_vendas]') AND type in (N'U'))
DROP TABLE [dbo].[dados_vendas]
GO

/****** Object:  Table [dbo].[dados_vendas]    Script Date: 18/03/2025 12:54:41 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[dados_vendas](
	[ID_VENDA] [nvarchar](max) NULL,
	[CODIGO_PRODUTO] [nvarchar](max) NULL,
	[NOME_PRODUTO] [nvarchar](max) NULL,
	[CATEGORIA_PRODUTO] [nvarchar](max) NULL,
	[MARCA_PRODUTO] [nvarchar](max) NULL,
	[CODIGO_CLIENTE] [nvarchar](max) NULL,
	[NOME_CLIENTE] [nvarchar](max) NULL,
	[IDADE_CLIENTE] [nvarchar](max) NULL,
	[SEXO] [nvarchar](max) NULL,
	[CIDADE_CLIENTE] [nvarchar](max) NULL,
	[DATA] [nvarchar](max) NULL,
	[QUANTIDADE] [nvarchar](max) NULL,
	[VALOR_TOTAL] [nvarchar](max) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


