class AddFirstPurchaseNotifiedToProducts < ActiveRecord::Migration[7.2]
  def change
    add_column :products, :first_purchase_notified, :boolean, default: false
  end
end
