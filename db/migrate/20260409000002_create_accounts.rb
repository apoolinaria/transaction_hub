class CreateAccounts < ActiveRecord::Migration[8.1]
  def change
    create_table :accounts do |t|
      t.references :user, null: false, foreign_key: true
      t.string :external_id, null: false
      t.string :source_type, null: false
      t.string :name, null: false
      t.string :institution
      t.string :currency
      t.jsonb :raw_payload, null: false, default: {}

      t.timestamps
    end

    add_index :accounts, [ :source_type, :external_id ], unique: true
  end
end
