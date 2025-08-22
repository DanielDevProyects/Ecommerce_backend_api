class ReportJob
  include Sidekiq::Job

  def perform(purchase_ids)
    purchases = Purchase.includes(:product, :customer).where(id: purchase_ids)


    # Generate Excel Report
    xlsx_package = Axlsx::Package.new

    # Define styles
    header_style = xlsx_package.workbook.styles.add_style(
      bg_color: "276CF5",   
      fg_color: "FFFFFF",   
      b: true,             
      sz: 12,
      alignment: { horizontal: :center }                
    )

    # Format for currency
    currency_style = xlsx_package.workbook.styles.add_style(
      format_code: '#,##0.00',
      sz: 10
    )

    xlsx_package.workbook.add_worksheet(name: "Compras del Día") do |sheet|
      sheet.add_row [
        "ID Producto", 
        "Producto", 
        "Cliente", 
        "Cantidad", 
        "Precio por Unidad",
        "Precio Total", 
        "Fecha de Compra"
      ], style: header_style

      purchases.each do |purchase|
        sheet.add_row [
          purchase.product_id,
          purchase.product.name,
          purchase.customer.full_name,
          purchase.quantity,
          purchase.price,
          purchase.total_price,
          purchase.created_at.to_date
        ], style: [
          nil, nil, nil, nil, 
          currency_style, 
          currency_style, 
          nil
        ]
      end
    end


    file_data = xlsx_package.to_stream.read

    admin_emails = User.where(role: :admin).pluck(:email)

    # Send Email
    ReportMailer.daily_purchase_report(admin_emails, file_data).deliver_now
  end

end