class CreatePurchases < ActiveRecord::Migration[7.2]
  def change
    create_table :purchases do |t|
      t.integer :product_id
      t.integer :customer_id

      t.timestamps
    end
  end
end
