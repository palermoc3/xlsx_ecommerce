# db/seeds.rb
require 'faker'

puts "♻️ Limpando banco de dados anterior..."
ItemPurchase.delete_all
Purchase.delete_all
Product.delete_all
Category.delete_all
Department.delete_all
User.delete_all
Coupon.delete_all

puts "🎟️ Criando cupons promocionais para enriquecer a análise..."
cupons = [
  Coupon.create!(code: "VALE10", discount_type: 0, discount_value: 10.00, active: true),
  Coupon.create!(code: "MEI5", discount_type: 0, discount_value: 5.00, active: true),
  Coupon.create!(code: "PROMOFREE", discount_type: 0, discount_value: 15.00, active: false) # Inativo para teste
]

puts "👤 Criando usuários fictícios (Clientes)..."
clientes = []
50.times do
  clientes << User.create!(
    name: Faker::Name.name,
    email: Faker::Internet.unique.email,
    cpf: Faker::IdNumber.brazilian_cpf,
    state: %w[SP RJ MG RS SC PR BA GO DF].sample,
    phone: Faker::Base.numerify("(##) 9####-####"),
  )
end

puts "📦 Criando infraestrutura de catálogo de produtos..."
departamentos = ["Eletrônicos", "Moda", "Casa & Cozinha", "Saúde & Beleza"]
departamentos.each do |dept_name|
  dept = Department.create!(name: dept_name, description: "Departamento de #{dept_name}")
  
  3.times do
    cat = Category.create!(name: Faker::Commerce.department(max: 1), department_id: dept.id)
    
    5.times do
      preco_venda = Faker::Commerce.price(range: 15.0..45.0)
      Product.create!(
        name: Faker::Commerce.product_name,
        price: preco_venda,
        cost_price: (preco_venda * 0.5).round(2),
        quantity: rand(50..200),
        description: Faker::Lorem.sentence,
        category_id: cat.id
      )
    end
  end
end

puts "💰 Gerando fluxo analítico de faturamento do MEI (Limite R$ 81.000,00)..."

anos_analise = [2024, 2025]
compras_por_ano = 1100
faturamento_alvo_anual = 80900.0
ticket_medio_alvo = faturamento_alvo_anual / compras_por_ano

produtos_disponiveis = Product.all

anos_analise.each do |ano|
  faturamento_acumulado_ano = 0.0
  puts "   -> Processando ano fiscal de #{ano}..."
  
  compras_por_ano.times do |i|
    is_last_purchase = (i == compras_por_ano - 1)
    
    if is_last_purchase
      total_pedido = faturamento_alvo_anual - faturamento_acumulado_ano
      total_pedido = ticket_medio_alvo if total_pedido <= 0 
    else
      total_pedido = ticket_medio_alvo * rand(0.75..1.25)
    end
    
    # --- CORREÇÃO MATEMÁTICA PROFISSIONAL ---
    # Arredondamos os fatores de entrada primeiro para garantir consistência exata
    total_pedido = total_pedido.round(2)
    shipping = rand(5.0..12.0).round(2)
    
    # Sorteia se usará cupom (20% de chance para dar variabilidade analítica)
    usar_cupom = rand < 0.2
    cupom_aplicado = usar_cupom ? cupons.sample : nil
    desconto = cupom_aplicado ? cupom_aplicado.discount_value.to_f : 0.0
    
    # O subtotal se torna o elemento derivado exato da equação para travar o total_amount
    subtotal_calculado = (total_pedido - shipping + desconto).round(2)
    
    if subtotal_calculado <= 10
      subtotal_calculado = 50.00
      shipping = 10.00
      total_pedido = subtotal_calculado + shipping - desconto
    end

    mes_aleatorio = rand(1..12)
    dia_aleatorio = rand(1..28)
    hora_aleatoria = rand(8..22)
    data_compra = DateTime.new(ano, mes_aleatorio, dia_aleatorio, hora_aleatoria, 0, 0)

    compra = Purchase.create!(
      user_id: clientes.sample.id,
      coupon_id: cupom_aplicado&.id,
      subtotal: subtotal_calculado,
      shipping_cost: shipping,
      discount_amount: desconto,
      total_amount: total_pedido,
      status: "delivered",
      payment_method: %w[pix credit_card debit_card boleto].sample,
      created_at: data_compra,
      updated_at: data_compra
    )
    
    # --- CORREÇÃO DA CONSISTÊNCIA DOS ITENS ---
    qtd_itens = rand(1..2)
    subtotal_restante = subtotal_calculado
    
    qtd_itens.times do |j|
      prod = produtos_disponiveis.sample
      is_last_item = (j == qtd_itens - 1)
      
      # O último item herda exatamente o resto da subtração para cravar o valor absoluto
      preco_item = is_last_item ? subtotal_restante : (subtotal_calculado / qtd_itens).round(2)
      subtotal_restante = (subtotal_restante - preco_item).round(2)
      
      ItemPurchase.create!(
        purchase_id: compra.id,
        product_id: prod.id,
        unit_price: preco_item,
        cost_price: (preco_item * 0.5).round(2),
        subtotal: preco_item,
        quantity: 1,
        created_at: data_compra,
        updated_at: data_compra
      )
    end
    
    faturamento_acumulado_ano += compra.total_amount
  end
  
  puts "    ✅ Ano fiscal #{ano} concluído com faturamento total de: R$ #{faturamento_acumulado_ano.round(2)}"
end

puts "🚀 Banco de dados completamente alimentado e pronto para os gráficos analíticos!"