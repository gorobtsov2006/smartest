class CreateQuestions < ActiveRecord::Migration[8.1]
  def change
    create_table :questions do |t|
      t.string :text
      t.string :answer
      t.references :category, null: false, foreign_key: true

      t.timestamps
    end
  end
end
