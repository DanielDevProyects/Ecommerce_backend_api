# Preview all emails at http://localhost:3000/rails/mailers/purchase_mailer
class PurchaseMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/purchase_mailer/first_purchase_notification
  def first_purchase_notification
    PurchaseMailer.first_purchase_notification
  end
end
