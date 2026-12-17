class RenameDescriptionToTitleInYourTable < ActiveRecord::Migration[8.0]
  def change
    rename_column :requests, :description, :title
  end
end
