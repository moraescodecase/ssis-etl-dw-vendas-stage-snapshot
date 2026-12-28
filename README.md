# ETL de vendas com histórico de alterações

![SQL Server](https://img.shields.io/badge/SQL%20Server-2019%2B-CC2927?logo=microsoftsqlserver&logoColor=white)
![SSIS](https://img.shields.io/badge/ETL-SSIS-0078D4)
![T-SQL](https://img.shields.io/badge/T--SQL-SCD%20%7C%20MERGE-1E293B)
![Azure](https://img.shields.io/badge/Nuvem-Azure%20Data%20Factory-0062AD)

Pipeline em **SSIS** que leva vendas de uma área de stage para um Data Warehouse em esquema estrela, sem perder o histórico quando um cadastro muda. Os dados são da base de exemplo AdventureWorks, da Microsoft.

Desenvolvido na graduação em Engenharia de Dados da faculdade **Infnet**.

![Pacote do SSIS executado com sucesso](docs/ssis_fluxo_controle.png)

| 60.393 | 18.484 | 606 | 0 |
|:---:|:---:|:---:|:---:|
| vendas carregadas | clientes | produtos | vendas com chave nula |

## Problema de negócio

Quando o nome ou o status de um cadastro muda no sistema de origem, sobrescrever o valor no Data Warehouse apaga o passado. O projeto responde a três necessidades:

- Saber como era o cadastro de um produto ou cliente em cada momento.
- Voltar atrás rapidamente se uma carga der errado.
- Auditar o que mudou na tabela de vendas.

## Arquitetura

```mermaid
flowchart LR
    A[(Stage<br/>4 tabelas)] --> B[Limpa a fato]
    B --> C[DimCliente<br/>SCD tipo 2]
    C --> D[DimProduto<br/>SCD tipo 2]
    D --> E[DimTempo<br/>insere ou atualiza]
    E --> F[FatoVenda<br/>3 buscas de chave]
    F --> G[(Data Warehouse)]
    G -.-> H[(Snapshot<br/>antes da carga)]
    G -.-> I[(Histórico<br/>da fato)]
```

## Modelo dimensional

```mermaid
erDiagram
    DimCliente ||--o{ FatoVenda : compra
    DimProduto ||--o{ FatoVenda : contem
    DimTempo ||--o{ FatoVenda : ocorre
    DimCliente {
        int DimCliente_PK PK
        string Cliente
        string Ativo
    }
    DimProduto {
        int DimProduto_PK PK
        string Produto
        datetime Data_INI
        datetime Data_FIM
    }
    DimTempo {
        int DimTempo_PK PK
        date Data
        int Ano
    }
    FatoVenda {
        int FatoVenda_PK PK
        int DimCliente_FK FK
        int DimProduto_FK FK
        int DimTempo_FK FK
        decimal ValorVenda
    }
```

## Como o histórico funciona

**SCD tipo 2** significa criar uma nova linha a cada alteração, em vez de sobrescrever. No fluxo de produtos, o Lookup separa três casos: produto novo, produto alterado e produto sem mudança.

![Fluxo de carga da dimensão produto](docs/ssis_produto.png)

**Teste realizado:** o nome do produto 1 foi alterado na origem e o pacote foi executado de novo. A versão antiga recebeu data de fim e a nova ficou vigente (`Data_FIM` nula).

![Duas versões do mesmo produto na dimensão](docs/scd2_resultado.png)

**Carga da fato:** as 60.393 vendas passam por três Lookups, que trocam os códigos da origem pelas chaves do Data Warehouse. Nenhuma linha se perdeu no caminho.

![Fluxo de carga da tabela fato](docs/ssis_fato.png)

## Outros recursos usados

| Recurso | Para que serve aqui |
|---|---|
| **Database Snapshot** | Foto do banco antes da carga, para desfazer tudo se algo der errado |
| **Tabela temporal** | O SQL Server guarda sozinho cada versão alterada ou apagada da `FatoVenda` |
| **Particionamento por ano** | Divide a `DimTempo` em quatro faixas: até 2006, 2007, 2008 e 2009 em diante |
| **MERGE** | Alternativa em T-SQL para a carga incremental de produtos |
| **Azure Data Factory** | Cópia de um CSV para o Azure SQL Database (140 linhas) |

Resultado do MERGE: três produtos novos inseridos e um atualizado.

![Saída do comando MERGE](docs/merge_resultado.png)

Execução do pipeline no Azure Data Factory:

![Pipeline do Azure Data Factory concluído](docs/adf_execucao.png)

## O que os dados mostram

![Vendas por mês](docs/vendas_mensais.png)

![Participação das categorias na receita e nas vendas](docs/receita_categoria.png)

- As vendas somam **US$ 29,36 milhões**, de julho de 2005 a julho de 2008, com pico em junho de 2008.
- **Bicicletas** são 25,2% das vendas e 96,5% da receita.
- Acessórios e vestuário só aparecem a partir de 2007.

## Limitações

- A fato é apagada e recarregada por inteiro a cada execução. Por isso, vendas antigas passam a apontar para a versão **atual** do produto ou cliente.
- Como a fato é uma tabela temporal, cada recarga também copia as linhas apagadas para o histórico, que cresce a cada execução.
- As quatro partições estão no mesmo filegroup (`PRIMARY`): a divisão é lógica, sem ganho de distribuição em disco.
- O MERGE sobrescreve o nome do produto quando ele muda (SCD tipo 1). O histórico completo é feito pelo pacote do SSIS.
- Depois da execução mostrada nas imagens, dois Lookups do pacote passaram a considerar só a versão vigente de clientes e produtos, e o script de validação foi dividido em quatro arquivos. Essas mudanças ainda não foram executadas.

## Estrutura do repositório

| Pasta | Conteúdo |
|---|---|
| `ssis/` | Projeto do Integration Services |
| `database/` | Script da área de stage e backup do banco de destino, compactados |
| `sql/` | Chaves, índices, snapshot, tabela temporal, validação, partições e MERGE |
| `data/` | CSV usado na carga do Azure |
| `docs/` | Imagens deste README e o script que gera os gráficos |

## Como executar

**Pré-requisitos:** SQL Server 2019 ou superior e Visual Studio com a extensão do Integration Services.

1. Extraia `database/DW_AT_DESTINO.zip` em `C:\Backup` e execute `database/02_restaurar_dw_destino.sql`.
2. Extraia `database/01_criacao_stage_origem.zip` na própria pasta e crie a área de stage: `sqlcmd -S localhost -E -i database\01_criacao_stage_origem.sql`
3. Execute os scripts `01` a `04` da pasta `sql/`.
4. Abra `ssis/ETL_DW_Vendas_SSIS.sln` e execute `Package.dtsx`.
5. Execute os scripts `05` a `08` para validar a carga, testar o histórico, particionar e fazer o MERGE.

Os scripts de criação são de execução única. Para repetir, restaure o backup.

## Outros projetos

- [Data Warehouse e BI de vendas de ponta a ponta (SSIS, SSAS e SSRS)](https://github.com/moraescodecase/ETL_AdventureWorks_DW)
- [Histórico de telecomunicações com tabela particionada (SSIS)](https://github.com/moraescodecase/ssis-etl-historico-acessos-telecom)
- [Cubo OLAP de vendas (SSAS multidimensional e MDX)](https://github.com/moraescodecase/ssas-multidimensional-dw-xyz)

## Autor

João Paulo Moraes, [@moraescodecase](https://github.com/moraescodecase)
