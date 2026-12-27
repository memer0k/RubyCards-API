class CreatePersonalCards < ActiveRecord::Migration[8.1]
  def change
    create_table :personal_cards do |t|
      t.references :user, null: false, foreign_key: true

      t.text :question, null: false
      t.json :options, null: false
      t.json :correct_options, null: false
      t.text :explanation, null: false

      t.timestamps
    end
  end
end