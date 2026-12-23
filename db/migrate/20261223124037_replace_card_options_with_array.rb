class ReplaceCardOptionsWithArray < ActiveRecord::Migration[8.1]
  def up
    add_column :cards, :options, :json

    execute <<~SQL
      UPDATE cards
      SET options = json_array(
        option_one,
        option_two,
        option_three
      )
    SQL

    change_column_null :cards, :options, false

    remove_columns :cards,
                   :option_one,
                   :option_two,
                   :option_three
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end