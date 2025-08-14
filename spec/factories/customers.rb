FactoryBot.define do
  factory :customer do
    first_name { "John" }
    last_name  { "Doe" }
    email      { "customer#{rand(1000)}@example.com" }
  end
end