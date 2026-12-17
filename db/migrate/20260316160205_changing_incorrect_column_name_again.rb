class ChangingIncorrectColumnNameAgain < ActiveRecord::Migration[8.0]
  def change
    rename_column :requests, :social_value_and_sustianability, :social_value_and_sustainability
  end
end
