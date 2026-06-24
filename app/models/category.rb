class Category < ApplicationRecord
  belongs_to :department
  has_many :products, dependent: :destroy
  validates :name, presence: true
end
