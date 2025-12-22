class AddSelectedCategoriesToGame < ActiveRecord::Migration[7.0]
  def change
    add_column :games, :selected_categories, :text, default: [].to_yaml
  end
end