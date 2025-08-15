require 'swagger_helper'
require 'rails_helper'

RSpec.describe "Products", type: :request do
  let!(:admin_user) { create(:user, :admin) }
  let!(:auth_headers) do
    payload = { user_id: admin_user.id, exp: 24.hours.from_now.to_i }
    jwt_token = JWT.encode(payload, Rails.application.credentials.secret_key_base, 'HS256')
    { Authorization: "Bearer #{jwt_token}" } # Usa la clave como un símbolo
  end

  # Crea los objetos de prueba que usaremos en los tests
  let!(:category_electronics) { create(:category, name: 'Electronics') }
  let!(:category_books) { create(:category, name: 'Books') }

  let!(:product_tv) { create(:product, name: 'Smart TV', categories: [category_electronics], price: 1000) }
  let!(:product_laptop) { create(:product, name: 'Gaming Laptop', categories: [category_electronics], price: 2000) }
  let!(:product_novel) { create(:product, name: 'Sci-Fi Novel', categories: [category_books], price: 20) }

  before do
    # Crea 5 compras para el Smart TV
    create_list(:purchase, 5, product: product_tv, total_price: 1000 * 5)

    # Crea 3 compras para el Gaming Laptop
    create_list(:purchase, 3, product: product_laptop, total_price: 2000 * 3)

    # Crea 1 compra para la novela
    create_list(:purchase, 1, product: product_novel, total_price: 20 * 1)
  end

  describe "GET /most_purchased_by_category" do
    path '/products/most_purchased_by_category' do
      get 'Retrieves most purchased products by category' do
        tags ['Products']
        
        response '200', 'Products retrieved successfully' do
          before do
            get '/products/most_purchased_by_category', headers: auth_headers
          end
          examples 'application/json' => {
            message: 'Productos más comprados por cada categoría obtenidos exitosamente',
            total_categories: 2,
            data: [
              {
                category: 'Books',
                products: [
                  {
                    name: 'Sci-Fi Novel',
                    purchase_count: 1
                  }
                ]
              },
              {
                category: 'Electronics',
                products: [
                  {
                    name: 'Smart TV',
                    purchase_count: 5
                  },
                  {
                    name: 'Gaming Laptop',
                    purchase_count: 3
                  }
                ]
              }
            ]
          }

          schema type: :object,
                 properties: {
                   message: { type: :string },
                   total_categories: { type: :integer },
                   data: {
                     type: :array,
                     items: {
                       type: :object,
                       properties: {
                         category: { type: :string },
                         products: {
                           type: :array,
                           items: {
                             type: :object,
                             properties: {
                               name: { type: :string },
                               purchase_count: { type: :integer }
                             },
                             required: %w[name purchase_count]
                           }
                         },
                         required: %w[category products]
                       }
                     }
                   }
                 },
                 required: %w[message total_categories data]
               
          it "returns a 200 response and the correct data" do
            expect(response).to have_http_status(:ok)
            json_response = JSON.parse(response.body, symbolize_names: true)
            expect(json_response[:message]).to eq('Productos más comprados por cada categoría obtenidos exitosamente')
            expect(json_response[:total_categories]).to eq(2)
            expect(json_response[:data].count).to eq(2)
          end
          
        end

        response '401', 'Unauthorized' do
          before do
            get '/products/most_purchased_by_category'
          end
          it "returns a 401 response" do
            expect(response).to have_http_status(:unauthorized)
          end

        end
      end
    end
  end

  describe "GET /most_collected_by_category" do
    path '/products/most_collected_by_category' do
      get 'Retrieves most collected products by category' do
        tags ['Products']

        response '200', 'Products retrieved successfully' do
          before do
            get '/products/most_collected_by_category', headers: auth_headers
          end

          examples 'application/json' => {
            message: 'Productos que mas han recaudado por cada categoría obtenidos exitosamente',
            total_categories: 2,
            data: [
              {
                category: 'Books',
                products: [
                  {
                    name: 'Sci-Fi Novel',
                    total_revenue: 20.0
                  }
                ]
              },
              {
                category: 'Electronics',
                products: [
                  {
                    name: 'Smart TV',
                    total_revenue: 25000.0
                  },
                  {
                    name: 'Gaming Laptop',
                    total_revenue: 18000.0
                  }
                ]
              }
            ]
          }

          schema type: :object,
                 properties: {
                   message: { type: :string },
                   total_categories: { type: :integer },
                   data: {
                     type: :array,
                     items: {
                       type: :object,
                       properties: {
                         category: { type: :string },
                         products: {
                           type: :array,
                           items: {
                             type: :object,
                             properties: {
                               name: { type: :string },
                               total_revenue: { type: :number }
                             },
                             required: %w[name total_revenue]
                           }
                         },
                         required: %w[category products]
                       }
                     }
                   }
                 },
                 required: %w[message total_categories data]
                   
          it "returns a 200 response and the correct data" do
            json_response = JSON.parse(response.body, symbolize_names: true)
            expect(response).to have_http_status(:ok)
            expect(json_response[:message]).to eq('Productos que mas han recaudado por cada categoría obtenidos exitosamente')
            expect(json_response[:total_categories]).to eq(2)
            expect(json_response[:data].count).to eq(2)
          end
          
        end

        response '401', 'Unauthorized' do
          before do
            get '/products/most_collected_by_category'
          end
          it "returns a 401 response" do
            expect(response).to have_http_status(:unauthorized)
          end
        end
      end
    end
  end
end

