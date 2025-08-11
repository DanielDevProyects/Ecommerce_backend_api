class ProductsController < ApplicationController
  def create
    @product = Product.new(product_params)
    @product.creator = current_user
    if @product.save
      render json: @product, status: :created
    else
      render json: @product.errors, status: :unprocessable_entity
    end
  end

  private

  def product_params
    params.require(:product).permit(:name, :description, :price, images: [], category_ids: [])
  end
end
