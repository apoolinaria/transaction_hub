class CreateCategories < ActiveRecord::Migration[8.1]
  def change
    create_table :categories do |t|
      t.references :category_group, null: false, foreign_key: true
      t.string :name, null: false

      t.timestamps
    end

    add_index :categories, [ :category_group_id, :name ], unique: true
    add_foreign_key :transactions, :categories
  end
end
