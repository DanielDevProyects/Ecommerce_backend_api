class PurchasesController < ApplicationController
  def create
    @purchase = Purchase.new(purchase_params)
  
    if @purchase.save
      # Notify the product creator if this is the first purchase
      if @purchase.product.purchases.count == 1
        PurchaseMailer.first_purchase_notification(@purchase).deliver_now
      end
      render json: { message: 'Tu compra ha sido realizada con éxito', purchase: @purchase }, status: :created
    else
      render json: { errors: @purchase.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
  end

  private

  def purchase_params
    params.require(:purchase).permit(:customer_id, :product_id, :quantity, :total_price, :price)
  end
end
