class CreateScrapingLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :scraping_logs do |t|
      t.references :search, null: false, foreign_key: true
      t.string :source
      t.string :action
      t.string :status
      t.jsonb :response_data
      t.text :error_message
      t.integer :duration_ms

      t.timestamps
    end
  end
end
