class ProductsController < ApplicationController
  before_action :authenticate_admin!, only: [ :get_most_purchased_products_by_category, :get_most_collected_products_by_category]

  def get_most_purchased_products_by_category
    most_purchased = Product
      .joins(:purchases, :categories)
      .select(
        'products.id',
        'products.name',
        'products.price',
        'products.description',
        'categories.name as category_name',
        'categories.id as category_id',
        'COUNT(purchases.id) as purchase_count',
        'SUM(purchases.total_price) as total_revenue'
      )
      .group('products.id, categories.id, categories.name')
      .order('categories.name ASC, COUNT(purchases.id) DESC')
    
    grouped_results = most_purchased.group_by(&:category_name)
    
    formatted_results = grouped_results.map do |category_name, products|
      {
        category: category_name,
        products: products.first(5).map do |product|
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

    render json: {
      message: 'Productos más comprados por cada categoría obtenidos exitosamente',
      data: formatted_results,
      total_categories: formatted_results.count
    }, status: :ok
  end

  def get_most_collected_products_by_category
  
    most_collected = Product
      .joins(:purchases, :categories)
      .select(
        'products.id',
        'products.name',
        'products.price',
        'products.description',
        'categories.name as category_name',
        'categories.id as category_id',
        'SUM(purchases.total_price) as total_revenue',
      )
      .group('products.id, categories.id, categories.name')
      .order('categories.name ASC, SUM(purchases.total_price) DESC')

    grouped_results = most_collected.group_by(&:category_name)

    formatted_results = grouped_results.map do |category_name, products|
      {
        category: category_name,
        products: products.first(3).map do |product|
          {
            id: product.id,
            name: product.name,
            price: product.price,
            description: product.description,
            total_revenue: product.total_revenue.to_f,
          }
        end
      }
    end

    render json: {
      message: 'Productos que mas han recaudado por cada categoría obtenidos exitosamente',
      data: formatted_results,
      total_categories: formatted_results.count
    }, status: :ok
  end
  
  private

  def product_params
    params.require(:product).permit(:name, :description, :price, images: [], category_ids: [])
  end
end
