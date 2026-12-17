class AddEpiCasFieldsToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :username, :string
    add_column :users, :account_type, :string
    add_column :users, :uid, :string
    add_column :users, :mail, :string
    add_column :users, :ou, :string
    add_column :users, :givenname, :string
    add_column :users, :sn, :string

    execute <<~SQL.squish
      UPDATE users
      SET username = LOWER(SPLIT_PART(email, '@', 1)),
          uid = LOWER(SPLIT_PART(email, '@', 1)),
          mail = email,
          givenname = forename,
          sn = surname
      WHERE email IS NOT NULL
        AND email <> ''
    SQL

    add_index :users, :username, unique: true, where: "username IS NOT NULL AND username <> ''"
    add_index :users, :uid, unique: true, where: "uid IS NOT NULL AND uid <> ''"
  end
end
