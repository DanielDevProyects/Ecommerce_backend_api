class FirstPurchaseNotificationJob
  include Sidekiq::Job

  def perform(purchase_id)
    purchase = Purchase.find_by(id: purchase_id)
    return unless purchase 
    
    PurchaseMailer.first_purchase_notification(purchase).deliver_now
   
  rescue ActiveRecord::RecordNotFound => e
    Rails.logger.warn "FirstPurchaseNotificationJob: Purchase with ID #{purchase_id} not found. Error: #{e.message}"
  rescue StandardError => e
    Rails.logger.error "FirstPurchaseNotificationJob: Error sending first purchase notification for Purchase ID #{purchase_id}. Error: #{e.message}"
    raise
  end
end