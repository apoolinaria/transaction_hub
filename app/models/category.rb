class Category < ApplicationRecord
  belongs_to :category_group
  has_many :transactions, dependent: :nullify

  validates :name, presence: true, uniqueness: { scope: :category_group_id }
end
