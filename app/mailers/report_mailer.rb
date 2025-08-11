class ReportMailer < ApplicationMailer
  def daily_purchase_report(admin_emails, report_file_data)
    attachments['reporte_diario.xlsx'] = { mime_type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', content: report_file_data }

    mail(
      to: admin_emails,
      subject: "Reporte de Compras Diarias - #{Date.yesterday.strftime('%d-%m-%Y')}"
    )
  end
end
