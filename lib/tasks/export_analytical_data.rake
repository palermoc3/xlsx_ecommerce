# lib/tasks/export_analytical_data.rake
require 'axlsx'

namespace :data do
  desc "Exporta toda a base de dados tratada e otimizada para IA com performance plena"
  task export_xlsx: :environment do
    filepath = Rails.root.join('db', 'dataset_analitico_mei.xlsx')
    p = Axlsx::Package.new
    wb = p.workbook

    puts "📊 Iniciando consolidação e tratamento de dados para IA (Modo Performance)..."

    wb.styles do |s|
      header_style = s.add_style bg_color: "1F4E78", fg_color: "FFFFFF", sz: 11, b: true, alignment: { horizontal: :center, vertical: :center }
      currency_style = s.add_style format_code: "R$ #,##0.00", alignment: { horizontal: :right }
      date_style = s.add_style format_code: "YYYY-MM-DD HH:MM:SS", alignment: { horizontal: :center }
      center_style = s.add_style alignment: { horizontal: :center }
      text_style = s.add_style alignment: { horizontal: :left }

      # --- ABA 1: TABELA FATO (VENDAS E ITENS CONSOLIDADOS) ---
      wb.add_worksheet(name: "Fato Vendas") do |sheet|
        sheet.add_row [
          "ID Venda", "Data Compra", "Ano", "Mês", "Dia", "Hora",
          "ID Cliente", "Estado Cliente", "VIP", 
          "Método Pagamento", "Status Venda", "Cupom Utilizado", 
          "Desconto Cupom (R$)", "Frete (R$)", "Total do Pedido (R$)", 
          "Produto", "Categoria", "Departamento", 
          "Preço Unitário Venda (R$)", "Preço Unitário Custo (R$)", 
          "Quantidade Item", "Subtotal Item (R$)", "Lucro Bruto Item (R$)"
        ], style: header_style

        # Carrega os cupons em memória para matar o N+1 de vez
        cupons_cache = Coupon.all.index_by(&:id)

        # Eager loading corrigido (incluindo o coupon se houvesse associação direta, ou usando o cache em memória)
        ItemPurchase.includes(purchase: :user, product: { category: :department }).find_each do |item|
          purchase = item.purchase
          product = item.product
          category = product.category
          department = category.department
          user = purchase.user
          data_hora = purchase.created_at
          
          # Evita bater no banco por linha
          cupom_code = purchase.coupon_id.present? ? cupons_cache[purchase.coupon_id]&.code : "NENHUM"
          lucro_bruto_item = (item.unit_price.to_f - item.cost_price.to_f) * item.quantity

          sheet.add_row [
            purchase.id,
            data_hora.strftime("%Y-%m-%d %H:%M:%S"),
            data_hora.year,
            data_hora.month,
            data_hora.day,
            data_hora.hour,
            user.id,
            user.state.to_s.upcase,
            user.vip ? "Sim" : "Não",
            purchase.payment_method.to_s,
            purchase.status.to_s,
            cupom_code,
            purchase.discount_amount.to_f,
            purchase.shipping_cost.to_f,
            purchase.total_amount.to_f,
            product.name,
            category.name,
            department.name,
            item.unit_price.to_f,
            item.cost_price.to_f,
            item.quantity,
            item.subtotal.to_f,
            lucro_bruto_item.round(2)
          ], style: [
            center_style, date_style, center_style, center_style, center_style, center_style,
            center_style, center_style, center_style, 
            center_style, center_style, center_style,
            currency_style, currency_style, currency_style,
            text_style, text_style, text_style,
            currency_style, currency_style, center_style, currency_style, currency_style
          ]
        end
      end
      puts "  ✅ Tabela 'Fato Vendas' estruturada sem queries N+1."

      # --- ABA 2: DIMENSÃO PRODUTOS ---
      wb.add_worksheet(name: "Dimensão Produtos") do |sheet|
        sheet.add_row [
          "ID Produto", "Nome Produto", "Categoria", "Departamento", 
          "Preço Atual (R$)", "Custo Atual (R$)", "Margem de Lucro (%)", "Estoque Atual"
        ], style: header_style

        Product.includes(category: :department).find_each do |product|
          margem = product.price > 0 ? (((product.price - product.cost_price) / product.price) * 100).round(2) : 0
          
          sheet.add_row [
            product.id,
            product.name,
            product.category.name,
            product.category.department.name,
            product.price.to_f,
            product.cost_price.to_f,
            "#{margem}%",
            product.quantity
          ], style: [center_style, text_style, text_style, text_style, currency_style, currency_style, center_style, center_style]
        end
      end
      puts "  ✅ Tabela 'Dimensão Produtos' estruturada."

      # --- ABA 3: DIMENSÃO CLIENTES (Agregações Otimizadas) ---
      wb.add_worksheet(name: "Dimensão Clientes") do |sheet|
        sheet.add_row [
          "ID Cliente", "Nome", "Email", "Estado (UF)", "VIP", "Total Gasto Histórico (R$)", "Frequência (Total Pedidos)"
        ], style: header_style

        # Padrão Pleno/Sênior: Mapeia agrupamentos agregados ANTES do loop. 
        # Reduz milhares de queries para apenas 2 queries globais no banco.
        puts "  -> Calculando métricas agregadas de clientes..."
        gastos_clientes = Purchase.where(status: "delivered").group(:user_id).sum(:total_amount)
        pedidos_clientes = Purchase.where(status: "delivered").group(:user_id).count

        User.find_each do |user|
          total_gasto = gastos_clientes[user.id] || 0.0
          total_pedidos = pedidos_clientes[user.id] || 0

          sheet.add_row [
            user.id,
            user.name,
            user.email,
            user.state.to_s.upcase,
            user.vip ? "Sim" : "Não",
            total_gasto.to_f,
            total_pedidos
          ], style: [center_style, text_style, text_style, center_style, center_style, currency_style, center_style]
        end
      end
      puts "  ✅ Tabela 'Dimensão Clientes' estruturada com alta performance."
    end

    p.serialize(filepath)
    puts "🚀 Dataset XLSX analítico consolidado e blindado contra lentidão: #{filepath}"
  end
end