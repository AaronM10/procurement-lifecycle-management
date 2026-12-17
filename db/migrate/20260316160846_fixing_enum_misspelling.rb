class FixingEnumMisspelling < ActiveRecord::Migration[8.0]
  def change
     execute <<-SQL
      ALTER TYPE procurement_route RENAME VALUE 'FutherCompetition' TO 'FurtherCompetition';
     SQL
  end
end
