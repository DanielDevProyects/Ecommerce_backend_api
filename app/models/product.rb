class Product < ApplicationRecord
  audited
  belongs_to :creator, class_name: 'User'

  has_and_belongs_to_many :categories
  has_many :purchases
  
  has_many_attached :images

  validates :name, presence: true
  validates :price, presence: true, numericality: { greater_than: 0 }
end
