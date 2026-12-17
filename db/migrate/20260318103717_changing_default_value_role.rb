class ChangingDefaultValueRole < ActiveRecord::Migration[8.0]
  def change
     change_column_default :users, :role, from: "Restricted", to: "Requester"
  end
end
