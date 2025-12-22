class CreateRounds < ActiveRecord::Migration[8.1]
  def change
    create_table :rounds do |t|
      t.integer :questions_answered
      t.integer :correct_answers
      t.datetime :started_at
      t.datetime :finished_at
      t.references :game, null: false, foreign_key: true
      t.references :player, null: false, foreign_key: true
      t.references :category, null: false, foreign_key: true

      t.timestamps
    end
  end
end
