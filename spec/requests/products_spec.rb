require 'swagger_helper'
require 'rails_helper'

RSpec.describe "Products", type: :request do
  let!(:admin_user) { create(:user, :admin) }
  let!(:auth_headers) do
    payload = { user_id: admin_user.id, exp: 24.hours.from_now.to_i }
    jwt_token = JWT.encode(payload, Rails.application.credentials.secret_key_base, 'HS256')
    { Authorization: "Bearer #{jwt_token}" }
  end

  let!(:category_electronics) { create(:category, name: 'Electronics') }
  let!(:category_books) { create(:category, name: 'Books') }

  let!(:product_tv) { create(:product, name: 'Smart TV', categories: [category_electronics], price: 1000) }
  let!(:product_laptop) { create(:product, name: 'Gaming Laptop', categories: [category_electronics], price: 2000) }
  let!(:product_novel) { create(:product, name: 'Sci-Fi Novel', categories: [category_books], price: 20) }

  before do
    create_list(:purchase, 5, product: product_tv, total_price: 1000 * 5)
    create_list(:purchase, 3, product: product_laptop, total_price: 2000 * 3)
    create_list(:purchase, 1, product: product_novel, total_price: 20 * 1)
  end

  # Add a product that has not been purchased to test the cache
  let!(:product_unpurchased_1) { create(:product, categories: [category_electronics]) }
  let!(:product_unpurchased_2) { create(:product, categories: [category_books]) }

  describe "GET /most_purchased_by_category" do
    path '/products/most_purchased_by_category' do
      get 'Retrieves most purchased products by category' do
        tags ['Products']
        
        response '200', 'Products retrieved successfully' do
          before do
            # First request to fill the cache
            get '/products/most_purchased_by_category', headers: auth_headers
            # Second request to ensure the cache is being used
            get '/products/most_purchased_by_category', headers: auth_headers
          end
        
          examples 'application/json' => {
            message: 'Productos más comprados por cada categoría obtenidos exitosamente',
            data: [
              {
                category: 'Books',
                products: [
                  {
                    name: 'Sci-Fi Novel',
                    purchase_count: 1,
                    total_revenue: 20.0,
                    id: 3,
                    price: 20.0,
                    description: 'Description for Sci-Fi Novel'
                  }
                ]
              },
              {
                category: 'Electronics',
                products: [
                  {
                    name: 'Smart TV',
                    purchase_count: 5,
                    total_revenue: 25000.0,
                    id: 1,
                    price: 1000.0,
                    description: 'Description for Smart TV'
                  },
                  {
                    name: 'Gaming Laptop',
                    purchase_count: 3,
                    total_revenue: 18000.0,
                    id: 2,
                    price: 2000.0,
                    description: 'Description for Gaming Laptop'
                  }
                ]
              }
            ],
            pagination: {
              total_items: 3,
              total_pages: 1,
              current_page: 1,
              per_page: 10
            }
          }

          # Updated schema to reflect the actual response structure
          schema type: :object,
                 properties: {
                   message: { type: :string },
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
                               id: { type: :integer },
                               name: { type: :string },
                               price: { type: :number },
                               description: { type: :string },
                               purchase_count: { type: :integer },
                               total_revenue: { type: :number },
                             },
                             required: %w[id name price description purchase_count total_revenue]
                           }
                         },
                         required: %w[category products]
                       }
                     }
                   },
                   pagination: {
                     type: :object,
                     properties: {
                       total_items: { type: :integer },
                       total_pages: { type: :integer },
                       current_page: { type: :integer },
                       per_page: { type: :integer }
                     },
                     required: %w[total_items total_pages current_page per_page]
                   }
                 },
                 required: %w[message data pagination]
               
          it "returns a 200 response and the correct data" do
            expect(response).to have_http_status(:ok)
            json_response = JSON.parse(response.body, symbolize_names: true)

            # Check the response structure
            expect(json_response[:message]).to eq('Productos más comprados por cada categoría obtenidos exitosamente')
            expect(json_response[:data].count).to eq(2) 
            expect(json_response[:pagination][:total_items]).to eq(3)
            expect(json_response[:pagination][:current_page]).to eq(1)
          end
          
        end
        
        # Check for unauthorized access
        response '401', 'Unauthorized' do
          it "returns a 401 response" do
            get '/products/most_purchased_by_category'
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
            # First request to fill the cache
            get '/products/most_collected_by_category', headers: auth_headers
            # Second request to ensure the cache is being used
            get '/products/most_collected_by_category', headers: auth_headers
          end

          # Updated example to reflect the actual response structure
          examples 'application/json' => {
            message: 'Productos que mas han recaudado por cada categoría obtenidos exitosamente',
            data: [
              {
                category: 'Books',
                products: [
                  {
                    name: 'Sci-Fi Novel',
                    total_revenue: 20.0,
                    id: 3,
                    price: 20.0,
                    description: 'Description for Sci-Fi Novel'
                  }
                ]
              },
              {
                category: 'Electronics',
                products: [
                   {
                    name: 'Smart TV',
                    total_revenue: 25000.0,
                    id: 1,
                    price: 1000.0,
                    description: 'Description for Smart TV'
                  },
                  {
                    name: 'Gaming Laptop',
                    total_revenue: 18000.0,
                    id: 2,
                    price: 2000.0,
                    description: 'Description for Gaming Laptop'
                  }
                 
                ]
              }
            ],
            pagination: {
              total_items: 3,
              total_pages: 1,
              current_page: 1,
              per_page: 10
            }
          }

          # Updated schema to reflect the actual response structure
          schema type: :object,
                 properties: {
                   message: { type: :string },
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
                               id: { type: :integer },
                               name: { type: :string },
                               price: { type: :number },
                               description: { type: :string },
                               total_revenue: { type: :number },
                             },
                             required: %w[id name price description total_revenue]
                           }
                         },
                         required: %w[category products]
                       }
                     }
                   },
                   pagination: {
                     type: :object,
                     properties: {
                       total_items: { type: :integer },
                       total_pages: { type: :integer },
                       current_page: { type: :integer },
                       per_page: { type: :integer }
                     },
                     required: %w[total_items total_pages current_page per_page]
                   }
                 },
                 required: %w[message data pagination]

          it "returns a 200 response and the correct data" do
            json_response = JSON.parse(response.body, symbolize_names: true)
            expect(response).to have_http_status(:ok)
            expect(json_response[:message]).to eq('Productos que mas han recaudado por cada categoría obtenidos exitosamente')
            expect(json_response[:data].count).to eq(2)
            expect(json_response[:pagination][:total_items]).to eq(3)
            expect(json_response[:pagination][:current_page]).to eq(1)

            
            electronics_data = json_response[:data].find { |d| d[:category] == 'Electronics' }
            expect(electronics_data[:products][0][:name]).to eq('Smart TV')
            expect(electronics_data[:products][1][:name]).to eq('Gaming Laptop')

            books_data = json_response[:data].find { |d| d[:category] == 'Books' }
            expect(books_data[:products][0][:name]).to eq('Sci-Fi Novel')
          end
        end
        # Check for unauthorized access
        response '401', 'Unauthorized' do
          it "returns a 401 response" do
            get '/products/most_collected_by_category'
            expect(response).to have_http_status(:unauthorized)
          end
        end
      end
    end
  end
end

