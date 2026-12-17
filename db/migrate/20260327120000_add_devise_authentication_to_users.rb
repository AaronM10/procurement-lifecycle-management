class AddDeviseAuthenticationToUsers < ActiveRecord::Migration[8.0]
  def up
    execute <<~SQL.squish
      UPDATE users
      SET email = LOWER(TRIM(COALESCE(email, '')))
    SQL

    change_column_default :users, :email, from: nil, to: ""
    change_column_null :users, :email, false, ""

    add_column :users, :encrypted_password, :string, null: false, default: ""
    add_column :users, :remember_created_at, :datetime
    add_column :users, :sign_in_count, :integer, default: 0, null: false
    add_column :users, :current_sign_in_at, :datetime
    add_column :users, :last_sign_in_at, :datetime
    add_column :users, :current_sign_in_ip, :string
    add_column :users, :last_sign_in_ip, :string

    add_index :users, "LOWER(email)", unique: true, name: "index_users_on_lower_email", where: "email <> ''"
  end

  def down
    remove_index :users, name: "index_users_on_lower_email"

    remove_column :users, :last_sign_in_ip
    remove_column :users, :current_sign_in_ip
    remove_column :users, :last_sign_in_at
    remove_column :users, :current_sign_in_at
    remove_column :users, :sign_in_count
    remove_column :users, :remember_created_at
    remove_column :users, :encrypted_password

    change_column_null :users, :email, true
    change_column_default :users, :email, from: "", to: nil
  end
end
