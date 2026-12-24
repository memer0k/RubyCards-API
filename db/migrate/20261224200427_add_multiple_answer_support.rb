class AddMultipleAnswerSupport < ActiveRecord::Migration[8.1]
  def up
    add_column :cards, :correct_options, :json
    add_column :study_results, :selected_options, :json

    execute <<~SQL
      UPDATE cards
      SET correct_options = json_array(correct_option)
    SQL

    execute <<~SQL
      UPDATE study_results
      SET selected_options = json_array(selected_option)
    SQL

    change_column_null :cards, :correct_options, false
    change_column_null :study_results, :selected_options, false

    remove_column :cards, :correct_option
    remove_column :study_results, :selected_option
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end