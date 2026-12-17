require "bcrypt"

class ResetDemoUserPasswords < ActiveRecord::Migration[8.0]
  DEMO_PASSWORD = "Password1234"

  DEMO_USERS = [
    { email: "admin@sheffield.ac.uk", forename: "Admin", surname: "User", role: "Admin" },
    { email: "procurement@sheffield.ac.uk", forename: "Procurement", surname: "User", role: "Procurement" },
    { email: "requester@sheffield.ac.uk", forename: "Requester", surname: "User", role: "Requester" },
    { email: "restricted@sheffield.ac.uk", forename: "Restricted", surname: "User", role: "Restricted" },
    { email: "emma.taylor@sheffield.ac.uk", forename: "Emma", surname: "Taylor", role: "Requester" },
    { email: "james.wilson@sheffield.ac.uk", forename: "James", surname: "Wilson", role: "Procurement" },
    { email: "sophie.martin@sheffield.ac.uk", forename: "Sophie", surname: "Martin", role: "Admin" },
    { email: "liam.anderson@sheffield.ac.uk", forename: "Liam", surname: "Anderson", role: "Restricted" },
    { email: "olivia.thomas@sheffield.ac.uk", forename: "Olivia", surname: "Thomas", role: "Requester" },
    { email: "noah.jackson@sheffield.ac.uk", forename: "Noah", surname: "Jackson", role: "Procurement" },
    { email: "isla.white@sheffield.ac.uk", forename: "Isla", surname: "White", role: "Admin" },
    { email: "harry.harris@sheffield.ac.uk", forename: "Harry", surname: "Harris", role: "Restricted" },
    { email: "amelia.clark@sheffield.ac.uk", forename: "Amelia", surname: "Clark", role: "Requester" },
    { email: "jack.lewis@sheffield.ac.uk", forename: "Jack", surname: "Lewis", role: "Procurement" },
    { email: "amojica1@sheffield.ac.uk", forename: "Aaron", surname: "Mojica", role: "Requester" }
  ].freeze

  class DemoUser < ActiveRecord::Base
    self.table_name = "users"
  end

  def up
    encrypted_password = BCrypt::Password.create(DEMO_PASSWORD).to_s

    DEMO_USERS.each do |user_data|
      user = DemoUser.find_or_initialize_by(email: user_data[:email])
      user.assign_attributes(
        forename: user_data[:forename],
        surname: user_data[:surname],
        role: user_data[:role],
        encrypted_password: encrypted_password
      )
      user.save!
    end
  end

  def down
    # Demo password resets are intentionally not reversible.
  end
end
