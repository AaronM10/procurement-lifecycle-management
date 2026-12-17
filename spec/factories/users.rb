# == Schema Information
#
# Table name: users
#
#  account_type        :string
#  id                  :bigint           not null, primary key
#  current_sign_in_at  :datetime
#  current_sign_in_ip  :string
#  email               :string           default(""), not null
#  encrypted_password  :string           default(""), not null
#  forename            :string
#  givenname           :string
#  last_sign_in_at     :datetime
#  last_sign_in_ip     :string
#  mail                :string
#  ou                  :string # department code
#  remember_created_at :datetime
#  role                :enum             default("requester"), not null
#  sign_in_count       :integer          default(0), not null
#  sn                  :string # surname
#  surname             :string
#  uid                 :string # unique identifier from LDAP
#  username            :string
#
# Indexes
#
#  index_users_on_lower_email  (lower((email)::text)) UNIQUE WHERE ((email)::text <> ''::text)
#  index_users_on_uid          (uid) UNIQUE WHERE (((uid)::text IS NOT NULL) AND ((uid)::text <> ''::text))
#  index_users_on_username     (username) UNIQUE WHERE (((username)::text IS NOT NULL) AND ((username)::text <> ''::text))
#
FactoryBot.define do
  factory :user do
    sequence(:username) { |n| "user#{n}" }
    sequence(:email) { |n| "user#{n}@sheffield.ac.uk" }
    forename { "Test" }
    surname { "User" }
    role { "Requester" }
    password { "Password1234" }
    password_confirmation { password }
  end
end
