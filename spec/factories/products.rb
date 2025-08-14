FactoryBot.define do
  factory :product do
    sequence(:name) { |n| "Product #{n}" }
    description { "This is a great product." }
    price { 100 }
    
    association :creator, factory: :user, role: :admin
    
    after(:create) do |product, evaluator|
      # Si no se asigna una categoría, crea una por defecto
      unless product.categories.any?
        product.categories << create(:category)
      end
    end
  end
end