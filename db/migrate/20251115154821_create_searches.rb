class CreateSearches < ActiveRecord::Migration[8.1]
  def change
    create_table :searches do |t|
      t.string :query
      t.string :location
      t.string :category
      t.integer :status
      t.integer :total_results
      t.integer :companies_found
      t.integer :whatsapp_found
      t.datetime :started_at
      t.datetime :completed_at
      t.text :error_message
      t.jsonb :search_params

      t.timestamps
    end
  end
end
