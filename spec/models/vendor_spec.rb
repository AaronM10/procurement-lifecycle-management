# == Schema Information
#
# Table name: vendors
#
#  id           :bigint           not null, primary key
#  address      :string
#  category     :enum
#  description  :string
#  email        :string
#  name         :string
#  phone_number :string
#
require 'rails_helper'

RSpec.describe Vendor, type: :model do
  describe "validations" do
    it "is valid with all fields filled" do
      expect(build(:vendor)).to be_valid
    end

    it "rejects empty contact details" do
      vendor = build(:vendor, email: "")

      expect(vendor).not_to be_valid
      expect(vendor.errors[:email]).to include("is invalid")
    end

    it "enforces phone numbers to be valid" do
      vendor = build(:vendor, phone_number: "123456")

      expect(vendor).not_to be_valid
      expect(vendor.errors[:phone_number]).to include("is invalid")
    end

    it "assumes UK default for phone numbers" do
      vendor = build(:vendor, phone_number: "07777777777")

      expect(vendor).to be_valid
      expect(Phonelib.parse(vendor.phone_number).full_international).to eq("+44 7777 777777")
      
    end

    it "accepts international phone numbers" do
      vendor = build(:vendor, phone_number: "+1 2345678900")

      expect(vendor).to be_valid
      expect(vendor.phone_number).to eq("+1 2345678900")
    end
  end
end
