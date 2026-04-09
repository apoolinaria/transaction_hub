class Transaction < ApplicationRecord
  belongs_to :account
  belongs_to :category, optional: true
  has_many :duplicate_transactions, foreign_key: :existing_transaction_id, dependent: :destroy

  validates :external_id, presence: true
  validates :amount_in_cents, presence: true, numericality: { only_integer: true }
  validates :transacted_on, presence: true
  validates :fingerprint, presence: true
end
