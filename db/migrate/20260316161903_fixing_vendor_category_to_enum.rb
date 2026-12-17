class FixingVendorCategoryToEnum < ActiveRecord::Migration[8.0]
  def change
     create_enum :vendor_category, ["IT","Facilities&Estates",
     "ResearchEquipment","CateringEvents","Training&Education"]
     execute <<-SQL
      ALTER TABLE vendors 
      ALTER COLUMN category TYPE vendor_category 
      USING category::vendor_category;
     SQL
  end
end
