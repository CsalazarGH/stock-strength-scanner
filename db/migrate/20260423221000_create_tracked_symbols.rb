class CreateTrackedSymbols < ActiveRecord::Migration[8.1]
  def change
    create_table :tracked_symbols do |t|
      t.string :symbol, null: false
      t.string :company_name
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :tracked_symbols, :symbol, unique: true
  end
end
