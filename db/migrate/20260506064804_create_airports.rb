class CreateAirports < ActiveRecord::Migration[8.1]
  def change
    create_table :airports do |t|
      t.string :code, null: false, index: { unique: true }
      t.string :name, null: false

      t.timestamps
    end
  end
end
