class DailyReportWorker
  include Sidekiq::Worker

  def perform
    
    purchase_ids = Purchase.where(created_at: (1.day.ago.beginning_of_day..1.day.ago.end_of_day)).pluck(:id)

    return if purchase_ids.empty?

    ReportJob.perform_async(purchase_ids)

    Rails.logger.info "Enqueued ReportJob with #{purchase_ids.count} purchases."

  end
end