# == Schema Information
#
# Table name: users
#
#  id                  :bigint           not null, primary key
#  current_sign_in_at  :datetime
#  current_sign_in_ip  :string
#  email               :string           default(""), not null
#  encrypted_password  :string           default(""), not null
#  forename            :string
#  last_sign_in_at     :datetime
#  last_sign_in_ip     :string
#  remember_created_at :datetime
#  role                :enum             default("requester"), not null
#  sign_in_count       :integer          default(0), not null
#  surname             :string
#
# Indexes
#
#  index_users_on_lower_email  (lower((email)::text)) UNIQUE WHERE ((email)::text <> ''::text)
#
#  index_users_on_lower_email  (lower((email)::text)) UNIQUE WHERE ((email)::text <> ''::text)


require 'rails_helper'

RSpec.describe User, type: :model do
  describe "validations" do
    it "is valid with a sheffield email address" do
      expect(build(:user)).to be_valid
    end

    it "normalizes the email before validation" do
      user = build(:user, email: "  Example@Sheffield.ac.uk ")

      user.validate

      expect(user.email).to eq("example@sheffield.ac.uk")
    end

    it "rejects non-sheffield email addresses" do
      user = build(:user, email: "student@gmail.com")

      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("must use a University of Sheffield email address")
    end

    it "enforces case-insensitive email uniqueness" do
      create(:user, email: "user@sheffield.ac.uk")
      duplicate_user = build(:user, email: "USER@sheffield.ac.uk")

      expect(duplicate_user).not_to be_valid
      expect(duplicate_user.errors[:email]).to include("has already been taken")
    end
  end

  describe "#generate_attributes_from_ldap_info" do
    it "copies LDAP details into the existing local profile fields" do
      user = build(
        :user,
        uid: ["abc123"],
        givenname: ["Alex"],
        sn: ["Smith"],
        mail: ["Alex.Smith@Sheffield.ac.uk"]
      )

      user.generate_attributes_from_ldap_info

      expect(user.username).to eq("abc123")
      expect(user.forename).to eq("Alex")
      expect(user.surname).to eq("Smith")
      expect(user.email).to eq("alex.smith@sheffield.ac.uk")
    end
  end

  describe "roles" do
    it "exposes enum predicate helpers" do
      user = build(:user, role: "Procurement")

      expect(user.role_procurement?).to be(true)
      expect(user.role_requester?).to be(false)
    end
  end

  describe "devise modules" do
    it "tracks sign in activity" do
      expect(described_class.devise_modules).to include(:trackable)
    end
  end

  describe "validating valid creations" do 
    it 'is valid with valid attributes' do
      user = User.new(email: 'test@sheffield.ac.uk', password: 'password1234')
      expect(user).to be_valid
    end

    it 'allows an SSO-backed user without a local password' do
      user = User.new(username: 'abc123', email: 'abc123@sheffield.ac.uk')
      expect(user).to be_valid
    end

    it 'is invalid without an email' do
      user = User.new(email: nil, password: 'password123')
      expect(user).not_to be_valid
    end

    it 'is invalid with a duplicate email' do
      User.create!(email: 'test@sheffield.ac.uk', password: 'password123')
      user = User.new(email: 'test@sheffield.ac.uk', password: 'password123')
      expect(user).not_to be_valid
    end
  end

end
