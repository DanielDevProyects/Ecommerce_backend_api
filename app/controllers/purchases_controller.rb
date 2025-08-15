class PurchasesController < ApplicationController
  before_action :authenticate_admin!, only: [:create, :get_list_purchases_by_admin, :get_list_purchases_count_by_granularity]

  def create
    @purchase = Purchase.new(purchase_params)
    Product.transaction do
      product_for_lock = @purchase.product.lock!
      if @purchase.save
        # Verify if it's the first purchase of the product
        if product_for_lock.purchases.count == 1
          PurchaseMailer.first_purchase_notification(@purchase).deliver_now
        end
        render json: { message: 'Tu compra ha sido realizada con éxito', purchase: @purchase }, status: :created
      else
        render json: { errors: @purchase.errors.full_messages }, status: :unprocessable_entity
      end
    end
  end

  def get_list_purchases_by_admin
    # Params
    date_from   = params[:date_from].to_datetime
    date_end    = params[:date_end].to_datetime
    id_category = params[:id_category]
    id_customer = params[:id_customer]
    id_admin    = params[:id_admin]

    purchases_by_admin = Purchase
      .joins(product: [:categories, :creator])
      .joins(:customer)
      .select(
        'purchases.id',
        'purchases.quantity',
        'purchases.total_price',
        'purchases.created_at',
        'products.name',
        'products.price',
        'customers.first_name',
        'customers.last_name',
      )
      # Filters
      .where('purchases.created_at >= ? AND purchases.created_at <= ?', date_from, date_end.end_of_day)
      .where('categories.id = ?', id_category)
      .where('customers.id = ?', id_customer)
      .where('users.id = ?', id_admin)
      .order('purchases.created_at DESC')

    render json: {
      message: 'Lista de compras obtenida exitosamente',
      data: purchases_by_admin,
    }
  end

  def get_list_purchases_count_by_granularity
    # Params
    date_from   = params[:date_from]
    date_end    = params[:date_end]
    id_category = params[:id_category]
    id_customer = params[:id_customer]
    id_admin    = params[:id_admin]
    granularity = params[:granularity]

    # Valid granularity
    valid_granularities = %w[hour day week month year]
    unless valid_granularities.include?(granularity)
      return render json: { error: "Granularidad inválida. Debe ser: #{valid_granularities.join(', ')}" }, status: :bad_request
    end

    purchases_base = Purchase
      .joins(product: [:categories, :creator])
      .joins(:customer)
      .where('purchases.created_at >= ?', date_from)
      .where('purchases.created_at <= ?', date_end.to_datetime.end_of_day)
      .group("date_trunc('#{granularity}', purchases.created_at)")
      .where('categories.id = ?', id_category)
      .where('customers.id = ?', id_customer)
      .where('users.id = ?', id_admin)

    # Grup by granularity
    count_by_granularity = purchases_base
      .select("date_trunc('#{granularity}', purchases.created_at) as time_unit, COUNT(purchases.id) as total_count")
      .group('time_unit')
      .order('time_unit ASC')

    # Format the response as a hash for the graph
    formatted_data = count_by_granularity.each_with_object({}) do |record, hash|
      time_key = case granularity
                 when 'hour'
                   record.time_unit.strftime('%Y-%m-%d %H:00')
                 when 'day'
                   record.time_unit.strftime('%Y-%m-%d')
                 when 'week'
                   record.time_unit.strftime('%Y-%m-%d')
                 when 'month'
                   record.time_unit.strftime('%Y-%m')
                 when 'year'
                   record.time_unit.strftime('%Y')
                 end
      hash[time_key] = record.total_count
    end

    render json: {
      message: "Cantidad de compras por #{granularity} obtenida exitosamente",
      data: formatted_data,
    }, status: :ok
  end

  private

  def purchase_params
    params.require(:purchase).permit(:customer_id, :product_id, :quantity, :total_price, :price)
  end
end
