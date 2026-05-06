class CreateBookings < ActiveRecord::Migration[8.1]
  def change
    create_table :bookings do |t|
      t.references :flight, null: false, foreign_key: true
      t.string :confirmation_code, null: false, index: { unique: true }

      t.timestamps
    end
  end
end
