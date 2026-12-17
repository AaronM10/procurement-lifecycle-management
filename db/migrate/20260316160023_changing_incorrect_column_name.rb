class ChangingIncorrectColumnName < ActiveRecord::Migration[8.0]
  def change
    rename_column :requests, :social_and_sustianability, :social_value_and_sustianability
  end
end
