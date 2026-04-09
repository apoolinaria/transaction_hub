class CreateSyncRuns < ActiveRecord::Migration[8.1]
  def change
    create_table :sync_runs do |t|
      t.string   :status, null: false, default: "running"
      t.datetime :started_at
      t.datetime :completed_at

      t.integer :records_fetched,    null: false, default: 0
      t.integer :records_inserted,   null: false, default: 0
      t.integer :records_updated,    null: false, default: 0
      t.integer :duplicates_skipped, null: false, default: 0
      t.integer :malformed_count,    null: false, default: 0

      t.text :error_log

      t.timestamps
    end

    add_index :sync_runs, :status
    add_index :sync_runs, :started_at
  end
end
