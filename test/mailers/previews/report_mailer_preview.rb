# Preview all emails at http://localhost:3000/rails/mailers/report_mailer
class ReportMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/report_mailer/daily_purchase_report
  def daily_purchase_report
    ReportMailer.daily_purchase_report
  end
end
