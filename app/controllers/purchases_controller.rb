class PurchasesController < ApplicationController
  before_action :authenticate_admin!, only: [:create, :get_list_purchases_by_admin, :get_list_purchases_count_by_granularity]

  def create
    @purchase = Purchase.new(purchase_params)

    Product.transaction do
      product_for_lock = Product.find(@purchase.product_id).lock!
      @purchase.save! 
      # Refresh the product to ensure we have the latest state
      product_for_lock.reload

      if product_for_lock.purchases.count == 1 && !product_for_lock.first_purchase_notified?
        product_for_lock.update!(first_purchase_notified: true)
        FirstPurchaseNotificationJob.perform_async(@purchase.id)
      end

      render json: { message: 'Tu compra ha sido realizada con éxito', purchase: @purchase }, status: :created
    rescue ActiveRecord::RecordNotFound
      render json: { errors: ["Product no encontrado."] }, status: :not_found
    rescue ActiveRecord::RecordInvalid => e
      render json: { errors: e.record.errors.full_messages }, status: :unprocessable_entity
    rescue StandardError => e
      Rails.logger.error "Purchase creation error: #{e.message}"
      render json: { errors: ['Ocurrió un error inesperado durante la creación de la compra.'] }, status: :internal_server_error
    end
  end

  def get_list_purchases_by_admin
    # Params for pagination
    page = params[:page].to_i
    per_page = params[:per_page].to_i
    page = 1 if page <= 0
    per_page = 10 if per_page <= 0
    offset = (page - 1) * per_page
    # Filter params
    date_from   = params[:date_from]&.to_datetime
    date_end    = params[:date_end]&.to_datetime
    id_category = params[:id_category]
    id_customer = params[:id_customer]
    id_admin    = params[:id_admin]

    # Define a cache key based on the parameters
    cache_key = "purchases_by_admin_#{page}_#{per_page}_#{date_from}_#{date_end}_#{id_category}_#{id_customer}_#{id_admin}"

    response = Rails.cache.fetch(cache_key, expires_in: 1.hour) do

      purchases = Purchase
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
                  .order('purchases.created_at DESC')

      # Apply filters if present
      purchases = purchases.where('purchases.created_at >= ?', date_from) if date_from.present?
      purchases = purchases.where('purchases.created_at <= ?', date_end.end_of_day) if date_end.present?
      purchases = purchases.where('categories.id = ?', id_category) if id_category.present?
      purchases = purchases.where('customers.id = ?', id_customer) if id_customer.present?
      purchases = purchases.where('users.id = ?', id_admin) if id_admin.present?

      
      # 2. Calculate the total count using the filtered query (before applying .select and .limit)
      total_items = purchases.count(:id) # Use count with a column to avoid the DISTINCT issue


      # 3. Add the select, order, and pagination to the final query
      paginated_purchases = purchases
                            .select(
                              'purchases.id',
                              'purchases.quantity',
                              'purchases.total_price',
                              'purchases.created_at',
                              'products.name',
                              'products.price',
                              'customers.first_name',
                              'customers.last_name'
                            )
                            .order('purchases.created_at DESC')
                            .limit(per_page)
                            .offset(offset)

      {
        message: 'Lista de compras obtenida exitosamente',
        data: paginated_purchases,
        pagination: {
          total_items: total_items,
          total_pages: (total_items.to_f / per_page).ceil,
          current_page: page,
          per_page: per_page,
        }
      }
    end

    render json: response, status: :ok
  end

  def get_list_purchases_count_by_granularity
    # 1. Obtener y validar parámetros
    date_from   = params[:date_from]
    date_end    = params[:date_end]
    id_category = params[:id_category]
    id_customer = params[:id_customer]
    id_admin    = params[:id_admin]
    granularity = params[:granularity]

    # 2. Validar granularidad
    valid_granularities = %w[hour day week month year]
    unless valid_granularities.include?(granularity)
      return render json: { error: "Granularidad inválida. Debe ser: #{valid_granularities.join(', ')}" }, status: :bad_request
    end

    # 3. Definir una clave de caché única para cada combinación de filtros
    cache_key = "purchases_count_by_granularity_#{granularity}_#{date_from}_#{date_end}_#{id_category}_#{id_customer}_#{id_admin}"

    response = Rails.cache.fetch(cache_key, expires_in: 1.hour) do
      # 4. Construir la consulta base para los filtros
      purchases_base = Purchase
        .joins(product: [:categories, :creator])
        .joins(:customer)

      # 5. Aplicar filtros si están presentes
      purchases_base = purchases_base.where('purchases.created_at >= ?', date_from) if date_from.present?
      purchases_base = purchases_base.where('purchases.created_at <= ?', date_end.to_datetime.end_of_day) if date_end.present?
      purchases_base = purchases_base.where('categories.id = ?', id_category) if id_category.present?
      purchases_base = purchases_base.where('customers.id = ?', id_customer) if id_customer.present?
      purchases_base = purchases_base.where('users.id = ?', id_admin) if id_admin.present?
      
      # 6. Obtener todos los datos agrupados
      count_by_granularity = purchases_base
        .select("date_trunc('#{granularity}', purchases.created_at) as time_unit, COUNT(purchases.id) as total_count")
        .group('time_unit')
        .order('time_unit ASC')

      # 7. Formatear la respuesta como un hash para el gráfico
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

      # 8. Construir la respuesta final
      {
        message: "Cantidad de compras por #{granularity} obtenida exitosamente",
        data: formatted_data
      }
    end

    render json: response, status: :ok
  end

  private

  def purchase_params
    params.require(:purchase).permit(:customer_id, :product_id, :quantity, :total_price, :price)
  end
end
