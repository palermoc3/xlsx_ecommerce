# Conselhos para o Agente RAG / XLSX — xlsx_ecommerce

Este documento é a fonte de verdade que um agente de IA (RAG ou XLSX Agent) deve consultar antes de responder qualquer pergunta de negócio sobre os dados deste projeto. Ele substitui a necessidade de o agente "adivinhar" estrutura de colunas, granularidade ou limitações do dataset.

## 1. Visão Geral do Dataset

Arquivo: `dataset_analitico_mei.xlsx`
Formato: modelo estrela (1 fato + 2 dimensões), pronto para consumo direto sem necessidade de joins complexos.

| Aba | Papel | Granularidade |
| --- | --- | --- |
| `Fato Vendas` | Fato — cada linha é um item vendido dentro de um pedido | 1 linha = 1 item de compra (`ItemPurchase`) |
| `Dimensão Produtos` | Dimensão — catálogo consolidado | 1 linha = 1 produto |
| `Dimensão Clientes` | Dimensão — clientes consolidados | 1 linha = 1 cliente |

**Regra de ouro para o agente:** a aba `Fato Vendas` é granular por item, não por pedido. Se a pergunta for sobre "pedidos" (ex: "quantos pedidos foram feitos"), o agente deve contar `ID Venda` distintos, não linhas da aba — várias linhas podem compartilhar o mesmo `ID Venda` quando o pedido tem mais de um item.

## 2. Dicionário de Dados

### 2.1 Aba `Fato Vendas`

| Coluna | Tipo | Significado |
| --- | --- | --- |
| `ID Venda` | Inteiro | Identificador do pedido (`Purchase`). Repete entre linhas do mesmo pedido com múltiplos itens. |
| `Data Compra` | Datetime | Data e hora completas do pedido. |
| `Ano` / `Mês` / `Dia` / `Hora` | Inteiro | Decomposição de `Data Compra`, já pronta para agrupamento sem parsing. |
| `ID Cliente` | Inteiro | Chave para `Dimensão Clientes.ID Cliente`. |
| `Estado Cliente` | String (UF) | Estado do cliente no momento da exportação. |
| `VIP` | String (`Sim`/`Não`) | Se o cliente é VIP. |
| `Método Pagamento` | String | Enum de pagamento (`pix`, `credit_card`, `debit_card`, etc.). |
| `Status Venda` | String | Status do pedido (ex: `delivered`). Hoje o dataset contém apenas pedidos com status final de venda concluída — **não há pedidos cancelados/reembolsados exportados**. |
| `Cupom Utilizado` | String | Código do cupom ou `NENHUM` se não houve cupom. |
| `Desconto Cupom (R$)` | Decimal | Valor de desconto aplicado a este item (rateado, quando o pedido tem múltiplos itens). |
| `Frete (R$)` | Decimal | Frete do pedido (repetido em todas as linhas do mesmo pedido). |
| `Total do Pedido (R$)` | Decimal | Total do pedido completo (repetido em todas as linhas do mesmo pedido) — **não é o total da linha/item**. |
| `Produto` | String | Nome do produto vendido nesta linha. |
| `Categoria` / `Departamento` | String | Classificação do produto **no momento da venda**. Pode divergir da classificação atual em `Dimensão Produtos` se o produto foi reclassificado depois. |
| `Preço Unitário Venda (R$)` | Decimal | Preço de venda unitário praticado nesta transação. |
| `Preço Unitário Custo (R$)` | Decimal | Custo unitário no momento da venda. |
| `Quantidade Item` | Inteiro | Quantidade vendida desta linha. |
| `Subtotal Item (R$)` | Decimal | `Preço Unitário Venda × Quantidade Item`. |
| `Lucro Bruto Item (R$)` | Decimal | `(Preço Unitário Venda − Preço Unitário Custo) × Quantidade Item`. Já calculado, não precisa ser derivado. |

**Atenção — duplicidade de Categoria/Departamento observada:** no dataset atual, o mesmo nome de categoria aparece associado a departamentos diferentes em linhas distintas (ex.: "Shoes" → Eletrônicos em uma linha, "Electronics" → Saúde & Beleza em outra). Isso é esperado porque a Categoria/Departamento são capturados **no momento da venda**, não normalizados globalmente. O agente não deve assumir que "Categoria X" sempre pertence ao mesmo Departamento — sempre usar o par (Categoria, Departamento) da própria linha ao agrupar.

### 2.2 Aba `Dimensão Produtos`

| Coluna | Tipo | Significado |
| --- | --- | --- |
| `ID Produto` | Inteiro | Chave do produto. |
| `Nome Produto` | String | Nome atual do produto. |
| `Categoria` / `Departamento` | String | Classificação **atual** do produto (pode diferir da classificação no momento de vendas passadas — ver nota acima). |
| `Preço Atual (R$)` | Decimal | Preço de venda vigente, não o preço histórico de cada transação. |
| `Custo Atual (R$)` | Decimal | Custo vigente. |
| `Margem de Lucro (%)` | String formatada (`"49.97%"`) | **Importante:** vem como texto com símbolo `%`, não como número. O agente precisa remover o `%` e converter para float antes de qualquer cálculo ou comparação numérica. |
| `Estoque Atual` | Inteiro | Estoque vigente no momento da exportação. |

### 2.3 Aba `Dimensão Clientes`

| Coluna | Tipo | Significado |
| --- | --- | --- |
| `ID Cliente` | Inteiro | Chave do cliente. |
| `Nome` | String | Nome do cliente. |
| `Email` | String | E-mail do cliente. |
| `Estado (UF)` | String | Estado atual do cliente. |
| `VIP` | String (`Sim`/`Não`) | Status VIP atual. |
| `Total Gasto Histórico (R$)` | Decimal | Soma de todos os pedidos do cliente — já agregado, não precisa somar `Fato Vendas` para isso. |
| `Frequência (Total Pedidos)` | Inteiro | Contagem de pedidos distintos do cliente — já agregado. |

## 3. Glossário de Negócio

- **Receita**: soma de `Total do Pedido (R$)` por pedido distinto (não por linha de item, para evitar contagem duplicada de frete/total quando há múltiplos itens).
- **Ticket médio**: receita total ÷ número de pedidos distintos (`ID Venda` únicos), no período analisado.
- **Lucro bruto**: soma de `Lucro Bruto Item (R$)` — este sim pode ser somado por linha, pois é granular por item.
- **Margem**: lucro bruto ÷ receita (ou subtotal), expressa em percentual.
- **Conversão**: visualizações de produto que resultaram em venda. **Não suportado no dataset atual** (ver seção 5).
- **Carrinho abandonado**: item em carrinho sem pedido associado. **Não suportado no dataset atual** (ver seção 5).
- **Cliente VIP**: cliente com flag `VIP = Sim`, atribuído por regra de negócio fora deste dataset (não há critério numérico exposto aqui).

## 4. Regras de Integridade que o Agente Pode Confiar

- `Total do Pedido (R$)` é sempre igual a `subtotal dos itens do pedido + Frete (R$) − Desconto Cupom (R$)` agregado por `ID Venda`.
- Não existem produtos com `Preço Atual (R$) ≤ Custo Atual (R$)` na `Dimensão Produtos` — essa regra é validada na origem (Rails) antes da exportação.
- Não existem itens com `Quantidade Item ≤ 0`.
- `Subtotal Item (R$)` sempre é igual a `Preço Unitário Venda (R$) × Quantidade Item`.

## 5. Perguntas Suportadas vs. Não Suportadas

### Suportadas diretamente pelo dataset atual

- Receita total e por período (ano/mês/dia), usando `Fato Vendas` agrupado por `ID Venda` único.
- Ticket médio por período.
- Produtos mais vendidos em quantidade e em receita.
- Lucro bruto e margem por produto, categoria ou departamento (usando a Categoria/Departamento **da própria linha de venda**, não da dimensão).
- Ranking de clientes por valor gasto e frequência (via `Dimensão Clientes`, já agregado).
- Concentração de receita/clientes por estado.
- Métodos de pagamento mais usados.
- Cupons mais utilizados e desconto total concedido por período.
- Produtos com estoque atual baixo (via `Dimensão Produtos`).

### Não suportadas pelo dataset atual — o agente deve recusar ou avisar a limitação

- Taxa de conversão por produto (visualizações → vendas): dados de `ProductView` existem no Rails mas não foram exportados para o xlsx.
- Carrinhos abandonados: dados de `Cart`/`CartItem` existem no Rails mas não foram exportados.
- Avaliações de produto (nota, comentário): dados de `Review` existem no Rails mas não foram exportados.
- Pedidos cancelados ou reembolsados: o dataset atual só contém vendas concluídas; não é possível calcular taxa de cancelamento a partir deste arquivo.
- Idade média de clientes: `birth_date` não está em `Dimensão Clientes`.

**Instrução para o agente:** ao receber uma pergunta da lista "não suportada", a resposta correta é informar a limitação explicitamente (ex.: "este dado não está disponível no dataset exportado atual, apenas na base Rails") em vez de inferir ou estimar um valor.

## 6. Versionamento

| Data | Mudança |
| --- | --- |
| Atual | Primeira versão do `dataset_analitico_mei.xlsx` em 3 abas (Fato Vendas, Dimensão Produtos, Dimensão Clientes). Não inclui `ProductView`, `Cart`/`CartItem` nem `Review`. |

Qualquer nova exportação que adicione abas (ex.: visualizações, carrinhos, avaliações) deve atualizar a seção 5 deste documento movendo os itens correspondentes de "não suportadas" para "suportadas", com o dicionário de dados da nova aba incluído na seção 2.
