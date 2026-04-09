class Account < ApplicationRecord
  belongs_to :user
  has_many :transactions, dependent: :destroy

  enum :source_type, { bank: "bank", credit_card: "credit_card" }

  validates :external_id, presence: true
  validates :source_type, presence: true
  validates :name, presence: true
end
