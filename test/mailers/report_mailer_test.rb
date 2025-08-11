require "test_helper"

class ReportMailerTest < ActionMailer::TestCase
  test "daily_purchase_report" do
    mail = ReportMailer.daily_purchase_report
    assert_equal "Daily purchase report", mail.subject
    assert_equal [ "to@example.org" ], mail.to
    assert_equal [ "from@example.com" ], mail.from
    assert_match "Hi", mail.body.encoded
  end
end
