# XLSX E-commerce

Base de dados Rails para simular um e-commerce orientado a análise por planilhas, agentes SQL, agentes RAG e futuras automações de BI/IA.

O projeto organiza entidades comerciais (clientes, catálogo, compras, cupons, carrinhos, avaliações) e exporta um dataset analítico em formato estrela (`dataset_analitico_mei.xlsx`) para ser consumido por agentes de IA.

## Visão do Produto

Este projeto serve como núcleo de dados para um agente que lê planilhas XLSX, entende o domínio do e-commerce e responde perguntas de negócio com base em tabelas estruturadas.

Casos de uso principais:

- **SQL Agent:** consultas sobre receita, ticket médio, clientes, produtos e categorias.
- **Forecast Agent:** previsão de vendas, lucro e estoque.
- **Recommendation Agent:** recomendações por similaridade, histórico e compra conjunta.
- **RAG Agent:** recuperação de regras de negócio, políticas, fluxo do e-commerce e documentação técnica. Ver `conselhos.md` para o documento já preparado para ingestão em RAG.
- **XLSX Agent:** leitura do `dataset_analitico_mei.xlsx` para responder perguntas padronizadas de negócio.

## Modelo de Domínio (Rails)

```text
User
├── Purchase
│   └── ItemPurchase
├── Cart
│   └── CartItem
├── ProductView
└── Review

Department
└── Category
    └── Product

Coupon
└── Purchase
```

## Entidades Implementadas

| Entidade | Finalidade | Status |
| --- | --- | --- |
| `User` | Clientes, dados demográficos, UF, VIP e data de cadastro | Implementado e validado |
| `Department` | Grandes áreas comerciais do catálogo | Implementado e validado |
| `Category` | Segmentação dos produtos dentro de departamentos | Implementado e validado |
| `Product` | Catálogo com preço, custo, estoque e status ativo | Implementado e validado (`price > cost_price`) |
| `Coupon` | Regras de desconto por código, tipo, valor e expiração | Implementado e validado (`code` único, `usable?`) |
| `Purchase` | Pedido/compra, valores financeiros, status e pagamento | Implementado e validado (`total_amount` conferido) |
| `ItemPurchase` | Itens vendidos, quantidade, preço, custo e subtotal | Implementado e validado (`subtotal = quantity * unit_price`) |
| `ProductView` | Eventos de visualização para análise de interesse e conversão | Implementado |
| `Cart` / `CartItem` | Carrinho ativo por usuário e seus itens | Implementado e validado |
| `Review` | Avaliações de produto com nota e comentário | Implementado e validado (`rating` entre 1 e 5) |

## Dataset Analítico Exportado: `dataset_analitico_mei.xlsx`

Arquivo gerado a partir da base Rails, em modelo estrela, pronto para consumo por agentes de IA. Estrutura completa e dicionário de dados em `conselhos.md`.

Abas:

1. **Fato Vendas** — uma linha por item vendido (granularidade de item de compra), já com lucro bruto calculado.
2. **Dimensão Produtos** — catálogo consolidado com margem de lucro já calculada.
3. **Dimensão Clientes** — clientes consolidados com total gasto histórico e frequência.

## Ordem de Carga para Planilhas (caso reimportadas)

1. `users`
2. `departments`
3. `categories`
4. `products`
5. `coupons`
6. `purchases`
7. `item_purchases`
8. `product_views`
9. `carts`
10. `cart_items`
11. `reviews`

Essa ordem evita falhas de chave estrangeira e mantém consistência entre cliente, catálogo e transações.

## Perguntas de Negócio Suportadas pelo Dataset

Lista completa, com indicação de quais campos do `dataset_analitico_mei.xlsx` respondem cada uma, está em `conselhos.md`. Resumo por área:

- **Receita e Vendas:** receita total/mensal, ticket médio, produtos mais vendidos, métodos de pagamento mais usados.
- **Margem e Lucro:** lucro bruto por produto/item, margem por categoria, produtos com alta venda e margem baixa.
- **Clientes:** melhores clientes por valor e frequência, concentração por estado, clientes VIP.
- **Catálogo e Estoque:** estoque atual por produto, produtos com preço abaixo do custo (validação impede isso na base atual).
- **Cupons:** cupons mais usados, desconto total concedido por período, cupons expirados.

Perguntas que **ainda não** são suportadas pelo dataset atual (faltam dados ou pipeline):

- Conversão por produto (views → vendas) e carrinhos abandonados: os dados existem em `ProductView`/`Cart` no Rails, mas **não estão exportados** no xlsx atual.
- Avaliações (`Review`): não estão presentes no `dataset_analitico_mei.xlsx`.

## Regras de Integridade

- `total_amount` é igual a `subtotal + shipping_cost - discount_amount` (validado com tolerância de R$0,01).
- Valores monetários usam `decimal`, nunca `float`.
- `Review#rating` está entre `1` e `5`.
- `User#email` é único e segue formato válido.
- `User#birth_date`, quando preenchido, representa cliente maior de 18 anos.
- `Product#price` é maior que `Product#cost_price` (garante margem positiva).
- `Product#price`, `Product#cost_price` e `Product#stock` não são negativos.
- `ItemPurchase#subtotal` é compatível com `quantity * unit_price`.
- `Coupon#code` é único; `usable?` verifica `active` e `expires_at` juntos.
- Chaves estrangeiras são carregadas antes das tabelas dependentes.

## Status Técnico Atual

- Migrations e schema de todas as entidades, com índices únicos em `users.email` e `coupons.code`.
- Validações de domínio completas conforme regras de integridade acima.
- `dependent: :destroy` / `:restrict_with_error` revisados nas associações para evitar registros órfãos.
- Suite de testes (`bin/rails test`) cobrindo: validações unitárias, fluxo de integração de compra completa, edge cases (valores-limite) e uma query de negócio (`MonthlyRevenueQuery`).
- `dataset_analitico_mei.xlsx` já gerado em modelo estrela.

Pontos pendentes para nível pleno completo:

- `db/seeds.rb` ainda não populando o banco Rails com o volume completo de 24 meses / ~1.100 compras por ano (estrutura do script já definida, falta execução).
- Pipeline de importação/exportação XLSX dentro do código Rails (hoje a exportação existe como artefato, não como rotina versionada).
- Camada de queries de negócio (seção 6 do roadmap) parcialmente coberta — só receita mensal implementada.
- Revisão de segurança/produção (`master.key`, banco de produção, Kamal) ainda não verificada.

## Documentos de Apoio

- `docs/agentes/paulo.md`: agente sênior responsável por revisar tarefas, qualidade técnica e prontidão para RAG.
- `docs/roadmap/pre-deploy-nivel-pleno.md`: checklist profissional do que falta antes de deploy em nível pleno.
- `conselhos.md`: documento consolidado para ingestão em RAG, com dicionário de dados completo do `dataset_analitico_mei.xlsx`, glossário de negócio e perguntas suportadas/não suportadas.
