# XLSX E-commerce

Base de dados Rails para simular um e-commerce orientado a análise por planilhas, agentes SQL, agentes RAG e futuras automações de BI/IA.

O objetivo do projeto é organizar entidades comerciais suficientes para responder perguntas sobre clientes, produtos, compras, carrinhos, avaliações, conversão e rentabilidade.

## Visão do Produto

Este projeto serve como núcleo de dados para um agente que lê planilhas XLSX, entende o domínio do e-commerce e responde perguntas de negócio com base em tabelas estruturadas.

Casos de uso principais:

- **SQL Agent:** consultas sobre receita, ticket médio, clientes, produtos e categorias.
- **Forecast Agent:** previsão de vendas, lucro e estoque.
- **Recommendation Agent:** recomendações por similaridade, histórico e compra conjunta.
- **RAG Agent:** recuperação de regras de negócio, políticas, fluxo do e-commerce e documentação técnica.
- **XLSX Agent:** leitura de planilhas exportadas para responder perguntas padronizadas de negócio.

## Modelo de Domínio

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
| `User` | Clientes, dados demográficos, UF, VIP e data de cadastro | Implementado |
| `Department` | Grandes áreas comerciais do catálogo | Implementado |
| `Category` | Segmentação dos produtos dentro de departamentos | Implementado |
| `Product` | Catálogo com preço, custo, estoque e status ativo | Implementado |
| `Coupon` | Regras de desconto por código, tipo, valor e expiração | Implementado |
| `Purchase` | Pedido/compra, valores financeiros, status e pagamento | Implementado com pontos de atenção |
| `ItemPurchase` | Itens vendidos, quantidade, preço, custo e subtotal | Implementado |
| `ProductView` | Eventos de visualização para análise de interesse e conversão | Implementado |
| `Cart` | Carrinho ativo por usuário | Implementado |
| `CartItem` | Produtos adicionados ao carrinho | Implementado |
| `Review` | Avaliações de produto com nota e comentário | Implementado |

## Ordem de Carga para Planilhas

Para importar dados por XLSX ou ETL, respeite esta ordem:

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

## Perguntas de Negócio para o Agente XLSX

O agente que lê planilhas deve priorizar estas perguntas:

### Receita e Vendas

- Qual foi a receita total por mês?
- Qual foi o ticket médio por período?
- Quais produtos mais venderam em quantidade?
- Quais produtos mais geraram receita?
- Quais categorias e departamentos mais faturaram?
- Quais métodos de pagamento são mais usados?

### Margem e Lucro

- Qual é o lucro bruto por produto?
- Qual é a margem por categoria?
- Quais produtos vendem muito, mas têm margem baixa?
- Quais produtos têm custo alto e baixa conversão?

### Clientes

- Quem são os melhores clientes por valor comprado?
- Quem são os clientes VIP com maior recorrência?
- Quais estados concentram mais clientes e receita?
- Qual é a idade média dos clientes, quando houver `birth_date`?

### Catálogo e Estoque

- Quais produtos estão ativos e com estoque baixo?
- Quais produtos têm estoque parado?
- Quais categorias possuem maior variedade de produtos?
- Quais produtos têm preço abaixo do custo?

### Conversão e Interesse

- Qual produto foi mais visualizado?
- Qual produto foi muito visualizado, mas pouco vendido?
- Qual é a taxa de conversão aproximada por produto?
- Quais itens estão em carrinhos abandonados?

### Avaliações

- Qual produto tem melhor avaliação média?
- Qual produto vende muito, mas é mal avaliado?
- Quais produtos têm poucas avaliações e alta venda?

### Cupons e Descontos

- Quais cupons geraram mais vendas?
- Qual foi o desconto total concedido por período?
- Existem compras com desconto maior que o esperado?
- Existem cupons expirados usados em compras?

## Regras de Integridade

- `total_amount` deve ser igual a `subtotal + shipping_cost - discount_amount`.
- Valores monetários devem usar `decimal` com precisão e escala, evitando `float`.
- `Review#rating` deve ficar entre `1` e `5`.
- `User#email` deve ser único e seguir formato válido.
- `User#birth_date`, quando preenchido, deve representar cliente maior de 18 anos.
- `Product#price` e `Product#cost_price` não devem ser negativos.
- `ItemPurchase#subtotal` deve ser compatível com `quantity * unit_price`.
- Chaves estrangeiras devem ser carregadas antes das tabelas dependentes.

## Status Técnico Atual

O projeto já possui:

- Migrations e schema das principais entidades do e-commerce.
- Relacionamentos básicos entre usuários, catálogo, compras, carrinhos, visualizações e avaliações.
- Validações iniciais em `User`, `Review` e `Purchase`.
- Referência de cupom em compras.
- Estrutura padrão Rails para testes de modelo.

Pontos que precisam de revisão antes de evoluir:



- Testes existem, mas ainda estão vazios.
- Seeds ainda não populam dados realistas para simular planilhas.
- Ainda não há rotina ETL/XLSX implementada.

## Documentos de Apoio

- `docs/agentes/paulo.md`: agente sênior responsável por revisar tarefas, qualidade técnica e prontidão para RAG.
- `docs/roadmap/pre-deploy-nivel-pleno.md`: checklist profissional do que falta antes de deploy em nível pleno.

