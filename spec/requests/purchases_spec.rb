require 'rails_helper'
require 'sidekiq/testing'

RSpec.describe "Purchases", type: :request do
  let!(:admin_user) { create(:user, :admin) }
  let!(:auth_headers) do
    payload = { user_id: admin_user.id, exp: 24.hours.from_now.to_i }
    jwt_token = JWT.encode(payload, Rails.application.credentials.secret_key_base, 'HS256')
    { 'Authorization' => "Bearer #{jwt_token}" }
  end

  let!(:customer) { create(:customer) }
  let!(:category) { create(:category) }
  let!(:product) { create(:product, categories: [category], creator: admin_user) }

  describe "GET /list_purchases_by_admin" do
    path '/purchases/list_purchases_by_admin' do
      get 'Retrieves a list of purchases for admin' do
        tags ['Purchases']
        
        parameter name: :date_from, in: :query, type: :string, description: 'Start date for purchases'
        parameter name: :date_end, in: :query, type: :string, description: 'End date for purchases'
        parameter name: :id_category, in: :query, type: :integer, description: 'Category ID'
        parameter name: :id_customer, in: :query, type: :integer, description: 'Customer ID'
        parameter name: :id_admin, in: :query, type: :integer, description: 'Admin ID'
        # Nuevos parámetros de paginación
        parameter name: :page, in: :query, type: :integer, description: 'Page number', required: false
        parameter name: :per_page, in: :query, type: :integer, description: 'Number of items per page', required: false

        response '200', 'Purchases list retrieved successfully' do
          before do
            Purchase.delete_all
            create(:purchase, product: product, customer: customer, created_at: 2.days.ago)
            create(:purchase, product: product, customer: customer, created_at: 1.day.ago)
          end

          let(:date_from) { 3.days.ago.to_date.to_s }
          let(:date_end) { Date.today.to_date.to_s }
          let(:id_category) { category.id }
          let(:id_customer) { customer.id }
          let(:id_admin) { admin_user.id }
          let(:page) { 1 }
          let(:per_page) { 10 }
          
          let(:query_params) do
            {
              date_from: date_from,
              date_end: date_end,
              id_category: id_category,
              id_customer: id_customer,
              id_admin: id_admin,
              page: page,
              per_page: per_page
            }
          end

          before do
            # Primera solicitud para llenar la caché
            get '/purchases/list_purchases_by_admin', params: query_params, headers: auth_headers
            # Segunda solicitud para asegurar que el caché se está utilizando
            get '/purchases/list_purchases_by_admin', params: query_params, headers: auth_headers
          end

          # Ejemplo actualizado para incluir la paginación
          examples 'application/json' => {
            message: 'Lista de compras obtenida exitosamente',
            data: [
              {
                id: 2,
                quantity: 1,
                total_price: '100.0',
                created_at: '2025-08-19T00:00:00.000Z',
                name: 'Product Name',
                price: '100.0',
                first_name: 'Customer First Name',
                last_name: 'Customer Last Name'
              },
              {
                id: 1,
                quantity: 1,
                total_price: '100.0',
                created_at: '2025-08-18T00:00:00.000Z',
                name: 'Product Name',
                price: '100.0',
                first_name: 'Customer First Name',
                last_name: 'Customer Last Name'
              }
            ],
            pagination: {
              total_items: 2,
              total_pages: 1,
              current_page: 1,
              per_page: 10
            }
          }

          # Schema actualizado para incluir la paginación
          schema type: :object,
            properties: {
              message: { type: :string },
              data: {
                type: :array,
                items: {
                  type: :object,
                  properties: {
                    id: { type: :integer },
                    quantity: { type: :integer },
                    total_price: { type: :string },
                    created_at: { type: :string, format: 'date-time' },
                    name: { type: :string },
                    price: { type: :string },
                    first_name: { type: :string },
                    last_name: { type: :string }
                  },
                  required: %w[id quantity total_price created_at name price first_name last_name]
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
            expect(json_response[:message]).to eq("Lista de compras obtenida exitosamente")
            expect(json_response[:data].size).to eq(2) # Expecting 2 purchases
            expect(json_response[:pagination][:total_items]).to eq(2)
          end
        end

        response '401', 'Unauthorized' do
          before do
            get '/purchases/list_purchases_by_admin'
          end
          it "returns a 401 response" do
            expect(response).to have_http_status(:unauthorized)
          end
        end
      end
    end
  end

  describe "GET /list_purchases_count_by_granularity" do
    path '/purchases/list_purchases_count_by_granularity' do
      get 'Retrieves purchase counts by granularity with caching' do
        tags ['Purchases']

        response '200', 'Purchases count retrieved successfully' do
          before do
            Purchase.delete_all
            @purchase_date_1 = 2.days.ago.in_time_zone('UTC').to_date
            @purchase_date_2 = 1.day.ago.in_time_zone('UTC').to_date
            create(:purchase, product: product, customer: customer, created_at: @purchase_date_1.to_time.in_time_zone('UTC'))
            create(:purchase, product: product, customer: customer, created_at: @purchase_date_2.to_time.in_time_zone('UTC'))
          end

          let(:params) do
            {
              granularity: 'day',
              date_from: 3.days.ago.to_date.to_s,
              date_end: Date.today.to_date.to_s,
              id_category: category.id,
              id_customer: customer.id,
              id_admin: admin_user.id
            }
          end

          before do
            get '/purchases/list_purchases_count_by_granularity', params: params, headers: auth_headers
          end

          it "returns a 200 response and correct data without pagination" do
            json_response = JSON.parse(response.body, symbolize_names: true)
            expect(response).to have_http_status(:ok)
            expect(json_response[:message]).to eq('Cantidad de compras por day obtenida exitosamente')
            expect(json_response[:data].keys.count).to eq(2)
            expect(json_response[:data][@purchase_date_1.strftime('%Y-%m-%d').to_sym]).to eq(1)
            expect(json_response[:data][@purchase_date_2.strftime('%Y-%m-%d').to_sym]).to eq(1)
            expect(json_response).not_to have_key(:pagination)
          end
        end
      end
    end
  end

  describe "POST /purchases (concurrency)" do
    path '/purchases' do
      post 'Handles concurrent purchase creation' do
        response '201', 'Purchase created successfully' do
          it "ensures only one first purchase notification is enqueued" do
            # Config sidekiq for testing and clear the queue
            Sidekiq::Testing.fake!
            Sidekiq::Queues['default'].clear

            fresh_product = create(:product, categories: [category], creator: admin_user)

            # First request
            post '/purchases', params: {
              purchase: {
                customer_id: customer.id,
                product_id: fresh_product.id,
                quantity: 1,
                total_price: fresh_product.price,
                price: fresh_product.price
              }
            }, headers: auth_headers

            # Second request
            post '/purchases', params: {
              purchase: {
                customer_id: customer.id,
                product_id: fresh_product.id,
                quantity: 1,
                total_price: fresh_product.price,
                price: fresh_product.price
              }
            }, headers: auth_headers

            
            expect(Purchase.where(product_id: fresh_product.id).count).to eq(2)
            expect(response).to have_http_status(:created)

            expect(FirstPurchaseNotificationJob.jobs.size).to eq(1)

            enqueued_purchase_id = FirstPurchaseNotificationJob.jobs.first['args'].first
            expect(Purchase.find(enqueued_purchase_id).product_id).to eq(fresh_product.id)
            
            # Deactivate Sidekiq testing mode
            Sidekiq::Testing.disable!
          end
        end
        
        response '401', 'Unauthorized' do
          it "returns a 401 response" do
            post '/purchases'
            expect(response).to have_http_status(:unauthorized)
          end
        end
      end
    end
  end
end
