FactoryBot.define do
  factory :user do
    first_name { "Alfredo" }
    last_name  { "Benavidez" }
    email      { "user#{rand(1000)}@example.com" }
    password   { "password123" }
    role       { :customer } # Por defecto, crea un usuario normal

    trait :admin do
      role { :admin }
    end
  end
end