class PurchaseMailer < ApplicationMailer
  
  def first_purchase_notification(purchase)
    @purchase = purchase
    @product_creator = purchase.product.creator
    admin_emails = User.where(role: :admin).pluck(:email)
    other_admins = admin_emails - [@product_creator.email]

    mail(
      to: @product_creator.email,
      cc: other_admins,
      subject: "Se ha realizado la primera compra del producto: #{@purchase.product.name}"
    )
  end
end
