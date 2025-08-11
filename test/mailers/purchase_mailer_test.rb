require "test_helper"

class PurchaseMailerTest < ActionMailer::TestCase
  test "first_purchase_notification" do
    mail = PurchaseMailer.first_purchase_notification
    assert_equal "First purchase notification", mail.subject
    assert_equal [ "to@example.org" ], mail.to
    assert_equal [ "from@example.com" ], mail.from
    assert_match "Hi", mail.body.encoded
  end
end
