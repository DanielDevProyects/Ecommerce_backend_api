require 'rails_helper'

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
  let!(:purchase1) { create(:purchase, product: product, customer: customer, created_at: 2.days.ago) }
  let!(:purchase2) { create(:purchase, product: product, customer: customer, created_at: 1.day.ago) }

  describe "GET /list_purchases_by_admin" do
    path '/purchases/list_purchases_by_admin' do
      get 'Retrieves a list of purchases for admin' do
        tags ['Purchases']
        security [ bearerAuth: [] ]
        parameter name: :date_from, in: :query, type: :string, description: 'Start date for purchases'
        parameter name: :date_end, in: :query, type: :string, description: 'End date for purchases'
        parameter name: :id_category, in: :query, type: :integer, description: 'Category ID'
        parameter name: :id_customer, in: :query, type: :integer, description: 'Customer ID'
        parameter name: :id_admin, in: :query, type: :integer, description: 'Admin ID'

        response '200', 'Purchases list retrieved successfully' do
          let!(:admin_user) { create(:user, :admin) }
          let!(:auth_headers) do
            payload = { user_id: admin_user.id, exp: 24.hours.from_now.to_i }
            jwt_token = JWT.encode(payload, Rails.application.credentials.secret_key_base, 'HS256')
            { 'Authorization' => "Bearer #{jwt_token}" }
          end

          let!(:customer) { create(:customer) }
          let!(:category) { create(:category) }
          let!(:product) { create(:product, categories: [category], creator: admin_user) }
          let!(:purchase1) { create(:purchase, product: product, customer: customer, created_at: 2.days.ago) }
          let!(:purchase2) { create(:purchase, product: product, customer: customer, created_at: 1.day.ago) }

          let(:date_from) { 3.days.ago.to_date.to_s }
          let(:date_end) { Date.today.to_date.to_s }
          let(:id_category) { category.id }
          let(:id_customer) { customer.id }
          let(:id_admin) { admin_user.id }

          before do
            get "/purchases/list_purchases_by_admin?date_from=#{date_from}&date_end=#{date_end}&id_category=#{id_category}&id_customer=#{id_customer}&id_admin=#{id_admin}", headers: auth_headers
          end

          examples 'application/json' => {
            message: 'Lista de compras obtenida exitosamente',
            data: [
              {
                id: 1,
                quantity: 1,
                total_price: '100.0',
                created_at: '2024-01-01T00:00:00.000Z',
                name: 'Product Name',
                price: '100.0',
                first_name: 'Customer First Name',
                last_name: 'Customer Last Name'
              }
            ]
          }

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
                  }
                }
              }
            },
            required: [ 'message', 'data' ]

          run_test! do |response|
            json_response = JSON.parse(response.body)
            expect(json_response["data"].size).to eq(2)
            expect(json_response["message"]).to eq("Lista de compras obtenida exitosamente")
          end
        end

        response '401', 'Unauthorized' do
          let!(:admin_user) { create(:user, :admin) }
          let!(:auth_headers) { {} } # No authentication headers

          let!(:customer) { create(:customer) }
          let!(:category) { create(:category) }
          let!(:product) { create(:product, categories: [category], creator: admin_user) }
          let!(:purchase1) { create(:purchase, product: product, customer: customer, created_at: 2.days.ago) }
          let!(:purchase2) { create(:purchase, product: product, customer: customer, created_at: 1.day.ago) }

          let(:date_from) { 3.days.ago.to_date.to_s }
          let(:date_end) { Date.today.to_date.to_s }
          let(:id_category) { category.id }
          let(:id_customer) { customer.id }
          let(:id_admin) { admin_user.id }

          before do
            get "/purchases/list_purchases_by_admin?date_from=#{date_from}&date_end=#{date_end}&id_category=#{id_category}&id_customer=#{id_customer}&id_admin=#{id_admin}", headers: auth_headers
          end

          run_test!
        end
      end
    end
  end

  describe "GET /list_purchases_count_by_granularity" do
    path '/purchases/list_purchases_count_by_granularity' do
      get 'Retrieves purchase counts grouped by granularity' do
        tags ['Purchases']
        security [ bearerAuth: [] ]
        parameter name: :date_from, in: :query, type: :string, description: 'Start date for purchases'
        parameter name: :date_end, in: :query, type: :string, description: 'End date for purchases'
        parameter name: :id_category, in: :query, type: :integer, description: 'Category ID'
        parameter name: :id_customer, in: :query, type: :integer, description: 'Customer ID'
        parameter name: :id_admin, in: :query, type: :integer, description: 'Admin ID'
        parameter name: :granularity, in: :query, type: :string, description: 'Granularity (hour, day, week, month, year)'

        response '200', 'Purchase counts retrieved successfully' do
          let!(:admin_user) { create(:user, :admin) }
          let!(:auth_headers) do
            payload = { user_id: admin_user.id, exp: 24.hours.from_now.to_i }
            jwt_token = JWT.encode(payload, Rails.application.credentials.secret_key_base, 'HS256')
            { 'Authorization' => "Bearer #{jwt_token}" }
          end

          let!(:customer) { create(:customer) }
          let!(:category) { create(:category) }
          let!(:product) { create(:product, categories: [category], creator: admin_user) }
          let!(:purchase1) { create(:purchase, product: product, customer: customer, created_at: 2.days.ago) }
          let!(:purchase2) { create(:purchase, product: product, customer: customer, created_at: 1.day.ago) }

          let(:date_from) { 3.days.ago.to_date.to_s }
          let(:date_end) { Date.today.to_date.to_s }
          let(:id_category) { category.id }
          let(:id_customer) { customer.id }
          let(:id_admin) { admin_user.id }
          let(:granularity) { 'day' }

          before do
            get "/purchases/list_purchases_count_by_granularity?date_from=#{date_from}&date_end=#{date_end}&granularity=#{granularity}&id_category=#{id_category}&id_customer=#{id_customer}&id_admin=#{id_admin}", headers: auth_headers
          end

          examples 'application/json' => {
            message: 'Cantidad de compras por day obtenida exitosamente',
            data: {
              "2024-01-01": 1,
              "2024-01-02": 1
            }
          }

          schema type: :object,
            properties: {
              message: { type: :string },
              data: {
                type: :object,
                additionalProperties: { type: :integer }
              }
            },
            required: [ 'message', 'data' ]

          run_test! do |response|
            json_response = JSON.parse(response.body)
            expect(response).to have_http_status(:ok)
            expect(json_response["message"]).to include("Cantidad de compras por day obtenida exitosamente")
            expect(json_response["data"].size).to eq(2)
          end
        end

        response '400', 'Invalid granularity' do
          let!(:admin_user) { create(:user, :admin) }
          let!(:auth_headers) do
            payload = { user_id: admin_user.id, exp: 24.hours.from_now.to_i }
            jwt_token = JWT.encode(payload, Rails.application.credentials.secret_key_base, 'HS256')
            { 'Authorization' => "Bearer #{jwt_token}" }
          end

          let!(:customer) { create(:customer) }
          let!(:category) { create(:category) }
          let!(:product) { create(:product, categories: [category], creator: admin_user) }
          let!(:purchase1) { create(:purchase, product: product, customer: customer, created_at: 2.days.ago) }
          let!(:purchase2) { create(:purchase, product: product, customer: customer, created_at: 1.day.ago) }

          let(:date_from) { 3.days.ago.to_date.to_s }
          let(:date_end) { Date.today.to_date.to_s }
          let(:id_category) { category.id }
          let(:id_customer) { customer.id }
          let(:id_admin) { admin_user.id }
          let(:granularity) { 'invalid' }

          before do
            get "/purchases/list_purchases_count_by_granularity?date_from=#{date_from}&date_end=#{date_end}&granularity=#{granularity}&id_category=#{id_category}&id_customer=#{id_customer}&id_admin=#{id_admin}", headers: auth_headers
          end

          run_test!
        end

        response '401', 'Unauthorized' do
          let!(:admin_user) { create(:user, :admin) }
          let!(:auth_headers) { {} } # No authentication headers

          let!(:customer) { create(:customer) }
          let!(:category) { create(:category) }
          let!(:product) { create(:product, categories: [category], creator: admin_user) }
          let!(:purchase1) { create(:purchase, product: product, customer: customer, created_at: 2.days.ago) }
          let!(:purchase2) { create(:purchase, product: product, customer: customer, created_at: 1.day.ago) }

          let(:date_from) { 3.days.ago.to_date.to_s }
          let(:date_end) { Date.today.to_date.to_s }
          let(:id_category) { category.id }
          let(:id_customer) { customer.id }
          let(:id_admin) { admin_user.id }
          let(:granularity) { 'day' }

          before do
            get "/purchases/list_purchases_count_by_granularity?date_from=#{date_from}&date_end=#{date_end}&granularity=#{granularity}&id_category=#{id_category}&id_customer=#{id_customer}&id_admin=#{id_admin}", headers: auth_headers
          end

          run_test!
        end
      end
    end
  end
end
