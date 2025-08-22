class ProductsController < ApplicationController
  before_action :authenticate_admin!, only: [ :get_most_purchased_products_by_category, :get_most_collected_products_by_category]

  def get_most_purchased_products_by_category
    # params for pagination
    page = params[:page].to_i
    per_page = params[:per_page].to_i
    page = 1 if page <= 0
    per_page = 10 if per_page <= 0
    offset = (page - 1) * per_page

    # Define a cache key based on the page and per_page parameters
    cache_key = "most_purchased_products_#{page}_#{per_page}"

    # Check if the result is already cached
    response = Rails.cache.fetch(cache_key, expires_in: 1.hour) do
   
      sql_query = <<-SQL
        WITH ranked_products AS (
          SELECT
            p.id, p.name, p.price, p.description,
            c.name AS category_name, c.id AS category_id,
            COUNT(pu.id) AS purchase_count, SUM(pu.total_price) AS total_revenue,
            ROW_NUMBER() OVER (PARTITION BY c.id ORDER BY COUNT(pu.id) DESC) AS rn
          FROM products p
          INNER JOIN categories_products pc ON p.id = pc.product_id
          INNER JOIN categories c ON pc.category_id = c.id
          INNER JOIN purchases pu ON p.id = pu.product_id
          GROUP BY p.id, c.id, c.name
        )
        SELECT
          id, name, price, description, category_name, category_id,
          purchase_count, total_revenue
        FROM ranked_products
        WHERE rn <= 5
        ORDER BY category_name ASC, purchase_count DESC
        LIMIT ? OFFSET ?;
      SQL

      most_purchased = Product.find_by_sql([sql_query, per_page, offset])

      # Format the results for each category
      grouped_results = most_purchased.group_by(&:category_name)
      formatted_results = grouped_results.map do |category_name, products|
        {
          category: category_name,
          products: products.map do |product|
            {
              id: product.id, name: product.name, price: product.price,
              description: product.description,
              purchase_count: product.purchase_count,
              total_revenue: product.total_revenue.to_f,
            }
          end
        }
      end

      total_items = Product.joins(:purchases).distinct.count

      # Prepare the response with pagination details
      {
        message: 'Productos más comprados por cada categoría obtenidos exitosamente',
        data: formatted_results,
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

  def get_most_collected_products_by_category
    # params for pagination
    page = params[:page].to_i
    per_page = params[:per_page].to_i
    page = 1 if page <= 0
    per_page = 10 if per_page <= 0
    offset = (page - 1) * per_page

    # Unique cache key based on pagination parameters
    cache_key = "most_collected_products_#{page}_#{per_page}"

    # Cache logic wraps the entire method
    response = Rails.cache.fetch(cache_key, expires_in: 1.hour) do
      
      sql_query = <<-SQL
        WITH ranked_products AS (
          SELECT
            p.id, p.name, p.price, p.description,
            c.name AS category_name, c.id AS category_id,
            COUNT(pu.id) AS purchase_count, SUM(pu.total_price) AS total_revenue,
            ROW_NUMBER() OVER (PARTITION BY c.id ORDER BY SUM(pu.total_price) DESC) AS rn
          FROM products p
          INNER JOIN categories_products pc ON p.id = pc.product_id
          INNER JOIN categories c ON pc.category_id = c.id
          INNER JOIN purchases pu ON p.id = pu.product_id
          GROUP BY p.id, c.id, c.name
        )
        SELECT
          id, name, price, description, category_name, category_id,
          purchase_count, total_revenue
        FROM ranked_products
        WHERE rn <= 3
        ORDER BY category_name ASC, total_revenue DESC
        LIMIT ? OFFSET ?;
      SQL

      most_collected = Product.find_by_sql([sql_query, per_page, offset])

      # Format the results
      grouped_results = most_collected.group_by(&:category_name)

      formatted_results = grouped_results.map do |category_name, products|
        {
          category: category_name,
          products: products.map do |product|
            {
              id: product.id,
              name: product.name,
              price: product.price,
              description: product.description,
              purchase_count: product.purchase_count,
              total_revenue: product.total_revenue.to_f,
            }
          end
        }
      end

      # Calculate total items for pagination
      total_items = Product.joins(:purchases).distinct.count

      {
        message: 'Productos que mas han recaudado por cada categoría obtenidos exitosamente',
        data: formatted_results,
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
  
  private

  def product_params
    params.require(:product).permit(:name, :description, :price, images: [], category_ids: [])
  end
end
