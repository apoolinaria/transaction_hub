class DuplicateTransaction < ApplicationRecord
  belongs_to :existing_transaction, class_name: "Transaction"
  belongs_to :account
  belongs_to :sync_run

  validates :external_id, presence: true
  validates :amount_cents, presence: true, numericality: { only_integer: true }
  validates :transacted_on, presence: true
  validates :fingerprint, presence: true
end
