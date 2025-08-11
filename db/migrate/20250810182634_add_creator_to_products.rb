class AddCreatorToProducts < ActiveRecord::Migration[7.2]
  def change
    add_reference :products, :creator, foreign_key: { to_table: :users }, null: false
  end
end
