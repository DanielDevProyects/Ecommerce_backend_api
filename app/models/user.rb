class User < ApplicationRecord
  has_secure_password

  enum role: { regular: "Regular", admin: "Administrador" }

  validates :email, presence: true, uniqueness: true
  validates :first_name, presence: true
  validates :last_name, presence: true

  def full_name
    self.first_name + ' ' + self.last_name
  end
end
