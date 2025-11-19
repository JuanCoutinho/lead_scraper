class CreateCompanies < ActiveRecord::Migration[8.1]
  def change
    create_table :companies do |t|
      t.string :name
      t.text :address
      t.decimal :latitude
      t.decimal :longitude
      t.string :city
      t.string :state
      t.string :country
      t.string :postal_code
      t.string :category
      t.string :website
      t.string :email
      t.decimal :rating
      t.integer :reviews_count
      t.string :google_place_id
      t.datetime :scraped_at

      t.timestamps
    end
    add_index :companies, :google_place_id, unique: true
  end
end
