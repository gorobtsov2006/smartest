class CreatePlayers < ActiveRecord::Migration[8.1]
  def change
    create_table :players do |t|
      t.string :name
      t.integer :score
      t.integer :turn_order
      t.references :game, null: false, foreign_key: true

      t.timestamps
    end
  end
end
