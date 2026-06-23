# Roadmap Pré-deploy — Nível Pleno

Este documento lista o que ainda pode ser feito antes do deploy para elevar o projeto de uma base inicial para um nível pleno de qualidade técnica.

## 1. Correções Bloqueantes

- Revisar `User#state`: decidir se será enum inteiro de UF ou string com sigla. (será enum eu decidi)
- Rodar `bin/rails test` após as correções estruturais.

## 2. Validações de Domínio

- Adicionar presença obrigatória para nomes de `Department`, `Category` e `Product`.
- Validar que `Product#price`, `Product#cost_price` e `Product#stock` não sejam negativos.
- Validadar que o `Product#price` seja maior que o  `Product#cost_price`.Pra ter lucro né.
- Validar que `ItemPurchase#quantity` seja maior que zero.
- Validar que `ItemPurchase#subtotal` corresponda a `quantity * unit_price`.
- Validar unicidade de `Coupon#code`.
- Validar regras de expiração e ativação de cupons.
- Definir comportamento para compras canceladas, reembolsadas e entregues.(escolha um padrão simples e eficiente pois é portifolio e é pra pleno)

## 3. Testes Automatizados

- Criar testes reais para `User`, incluindo email, maioridade, normalização de nome e UF.
- Criar testes para `Purchase`, cobrindo total financeiro correto e incorreto.
- Criar testes para `Review`, cobrindo notas válidas e inválidas.
- Criar testes de associação entre catálogo, compra, carrinho e visualizações.
- Criar fixtures ou factories com dados coerentes de e-commerce.
- Garantir que `bin/rails test` rode sem erros em ambiente limpo.

## 4. Seeds e Dados de Demonstração

- Criar `db/seeds.rb` idempotente com departamentos, categorias, produtos, cupons e clientes.
- Gerar compras com diferentes status, métodos de pagamento e períodos.
- Criar visualizações de produto para medir conversão.
- Criar carrinhos abandonados.
- Criar avaliações positivas, neutras e negativas.
- Garantir massa de dados suficiente para perguntas de negócio.
- Definição do Escopo Temporal: O loop deve gerar dados distribuídos uniformemente ao longo de 24 meses (2 anos cheios), retroagindo a partir do ano corrente.
- Distribuição Baseada em Metas: Para cada ano, fixar a meta de 1.100 registros de purchases. 
- O script deve calcular o peso de cada mês para diluir essas compras de forma realista (ex: dezembro e novembro vendem ligeiramente mais devido à sazonalidade, mas mantendo a média de ~91 compras mensais).  
- Amarração do Ticket Médio: Para garantir os R$ 81.000,00 cravados (ou uma variação segura de até R$ 80.950,00 para não estourar a lei do MEI), cada compra gerada deve ter seu total_amount flutuando estritamente em torno de R$ 73,63.  
- Alinhamento com o Schema:Criar os registros pai primeiro (User, Department, Category, Product).  Para cada purchase, vincular um user_id aleatório com role de cliente.  Popular as tabelas dinâmicas pivot (item_purchases), garantindo que a soma dos subtotal dos itens + shipping_cost deduzido o discount_amount bata exatamente com o total_amount salvo na tabela purchases.  
- Atribuir os enums de payment_method (pix, credit_card, etc.) e forçar status: 'delivered' e paid: true para simular faturamento líquido real.  

## 5. Pipeline XLSX/ETL

- Definir layout oficial das planilhas de entrada.
- Criar importador XLSX com validação de colunas obrigatórias.
- Registrar erros de importação por linha e por planilha.
- Garantir ordem de carga respeitando chaves estrangeiras.
- Criar exportação XLSX para análises recorrentes, se necessário.
- Documentar exemplos de planilhas aceitas.

## 6. Consultas de Negócio

- Criar camada de queries ou services para receita mensal.
- Criar cálculo de ticket médio.
- Criar ranking de produtos, categorias e clientes.
- Criar análise de margem e lucro bruto.
- Criar cálculo de conversão por produto usando visualizações e vendas.
- Criar análise de carrinho abandonado.
- Criar análise de produtos bem vendidos e mal avaliados.

## 7. Qualidade Rails

- Padronizar formatação com RuboCop já presente no projeto.
- Revisar nomes de models e tabelas, especialmente `ItemPurchase`.
- Adicionar índices para campos consultados com frequência, como email, código de cupom, status e datas.
- Configurar constraints de banco para campos críticos.
- Revisar `dependent:` em associações para evitar registros órfãos.
- Configurar logs e tratamento de erros de importação.

## 8. Segurança e Produção

- Remover `config/master.key` do repositório se ele estiver versionado.
- Garantir uso de credentials por ambiente.
- Revisar variáveis sensíveis antes do deploy.
- Configurar banco de produção fora do SQLite, se o deploy exigir PostgreSQL ou similar.
- Configurar backup, restore e migrações seguras.
- Validar configurações do Kamal/Docker antes de publicar.

## 9. Documentação para RAG

- Manter README como fonte executiva do domínio.
- Manter `docs/agentes/paulo.md` como contrato do agente revisor.
- Criar glossário de negócio com termos como receita, lucro, margem, conversão e ticket médio.
- Criar dicionário de dados com tabela, campo, tipo e significado.
- Documentar perguntas suportadas e perguntas ainda não suportadas.
- Versionar mudanças importantes de regra de negócio.

## 10. Critério de Pronto para Deploy

O projeto pode ser considerado em nível pleno quando:

- A aplicação inicializa sem erro.
- Todas as migrations rodam em ambiente limpo.
- Testes principais passam.
- Seeds geram dados úteis para análise.
- O agente XLSX consegue responder às perguntas prioritárias.
- As regras financeiras possuem validação e teste.
- A documentação RAG está clara, atualizada e coerente com o código.

