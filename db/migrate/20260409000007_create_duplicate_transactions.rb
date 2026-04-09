# the purpose of this table is to track duplicate transactions that are detected by the sync run
# it used to for debugging and to prevent duplicate transactions from being inserted into the database
class CreateDuplicateTransactions < ActiveRecord::Migration[8.1]
  def change
    create_table :duplicate_transactions do |t|
      t.references :existing_transaction, null: false, foreign_key: { to_table: :transactions }
      t.references :sync_run, null: false, foreign_key: true

      # the account this duplicate belongs to
      t.references :account, null: false, foreign_key: true

      # mirror of the incoming record's fields
      t.string  :external_id,   null: false
      t.integer :amount_cents,  null: false
      t.string  :description
      t.date    :transacted_on, null: false
      t.string  :fingerprint,   null: false
      t.jsonb   :raw_payload,   null: false, default: {}

      t.timestamps
    end

    add_index :duplicate_transactions, :fingerprint
    add_index :duplicate_transactions, [ :account_id, :external_id ]
  end
end
