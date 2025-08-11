class AddDetailsToPurchases < ActiveRecord::Migration[7.2]
  def change
    add_column :purchases, :quantity, :integer
    add_column :purchases, :price, :decimal
    add_column :purchases, :total_price, :decimal
  end
end
