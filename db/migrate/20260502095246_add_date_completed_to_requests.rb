class AddDateCompletedToRequests < ActiveRecord::Migration[8.0]
  def change
    add_column :requests, :date_completed, :datetime unless column_exists?(:requests, :date_completed)
  end
end
