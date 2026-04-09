class CreateTransactions < ActiveRecord::Migration[8.1]
  def change
    create_table :transactions do |t|
      t.references :account, null: false, foreign_key: true
      t.references :category, null: true, foreign_key: false

      t.string  :source_type, null: false
      t.string  :external_id, null: false

      t.integer :amount_in_cents, null: false
      t.string  :description
      t.date    :transacted_on, null: false
      t.string  :fingerprint, null: false

      t.jsonb :raw_payload, null: false, default: {}

      t.timestamps
    end

    add_index :transactions, [ :source_type, :external_id ], unique: true
    add_index :transactions, :fingerprint
    add_index :transactions, :transacted_on
    add_index :transactions, :amount_in_cents
  end
end
