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
FactoryBot.define do
  factory :vendor do
    address { "123 Test Street, Test County, TC1 2AB" }
    category { "IT" }
    description { "This vendor is for testing" }
    email { "test@vendor.com" }
    name { "Test Vendor" }
    phone_number { "+441234567890" }
  end
end
