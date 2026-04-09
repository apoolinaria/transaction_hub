class Transaction < ApplicationRecord
  belongs_to :account
  belongs_to :category, optional: true

  enum :source_type, { bank: "bank", credit_card: "credit_card" }

  validates :external_id, presence: true
  validates :source_type, presence: true
  validates :amount_in_cents, presence: true, numericality: { only_integer: true }
  validates :transacted_on, presence: true
  validates :fingerprint, presence: true
end
