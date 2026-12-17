class CreateUserAndRequestTables < ActiveRecord::Migration[8.0]
  def change
    create_enum :role, ["Admin", "Procurement", "Requester","Restricted"]
    create_table :users do |t|
        t.string :forename
        t.string :surname
        t.string :email
        t.enum :role ,enum_type: "role", default: "Restricted", null: false
    end
    
    create_table :vendors do |t|
        t.string :name
        t.string :description
        t.string :category
        t.string :phone_number
        t.string :email
        t.string :address
    end
  end
end
