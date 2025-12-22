class CreateGames < ActiveRecord::Migration[8.1]
  def change
    create_table :games do |t|
      t.integer :time_limit
      t.integer :questions_per_round
      t.string :current_state

      t.timestamps
    end
  end
end
