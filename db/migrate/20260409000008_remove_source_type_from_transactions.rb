class RemoveSourceTypeFromTransactions < ActiveRecord::Migration[8.1]
  def change
    remove_index :transactions, [ :source_type, :external_id ]
    add_index :transactions, [ :account_id, :external_id ], unique: true
    remove_column :transactions, :source_type, :string
  end
end
