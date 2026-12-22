class CreateLearningTables < ActiveRecord::Migration[8.1]
  def change
    create_table :topics do |t|
      t.string :name, null: false
      t.text :description, null: false
      t.timestamps
    end

    add_index :topics, :name, unique: true

    create_table :cards do |t|
      t.references :topic, null: false, foreign_key: true
      t.text :question, null: false
      t.string :option_one, null: false
      t.string :option_two, null: false
      t.string :option_three, null: false
      t.integer :correct_option, null: false
      t.text :explanation, null: false
      t.timestamps
    end

    add_index :cards, [:topic_id, :question], unique: true

    create_table :study_results do |t|
      t.references :user, null: false, foreign_key: true
      t.references :card, null: false, foreign_key: true
      t.integer :selected_option, null: false
      t.boolean :correct, null: false
      t.timestamps
    end
  end
end
