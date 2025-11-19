class CreatePhones < ActiveRecord::Migration[8.1]
  def change
    create_table :phones do |t|
      t.references :company, null: false, foreign_key: true
      t.string :number
      t.string :raw_number
      t.string :country_code
      t.boolean :is_mobile
      t.boolean :is_whatsapp
      t.datetime :whatsapp_verified_at
      t.integer :phone_type

      t.timestamps
    end
  end
end
