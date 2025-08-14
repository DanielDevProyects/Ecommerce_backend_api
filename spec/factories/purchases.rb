FactoryBot.define do
  factory :purchase do
    association :product
    association :customer
    quantity { 1 }
    total_price { 100.0 }
    created_at { "2025-08-12 10:00:00" }
  end
end