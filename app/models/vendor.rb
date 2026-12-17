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
class Vendor < ApplicationRecord
  enum :category, { IT: "IT", FacilitiesAndEstates: "Facilities&Estates", ResearchEquipment: "ResearchEquipment", CateringEvents: "CateringEvents", TrainingAndEducation: "Training&Education" }

  #Links the vendor to many contract
  has_many :contracts

  # Validation
  before_save :normalise_phone_number

  validates :name, :category, :address, :phone_number, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validate :phone_number_is_valid

  private

  def normalise_phone_number
    self.phone_number = Phonelib.parse(phone_number).full_e164
  end

  def phone_number_is_valid
    errors.add(:phone_number, "is invalid") unless Phonelib.valid?(phone_number)
  end

  def sending_admin_email_about_new_vendor
      host = Rails.env.production? ? "app.example.com" : "localhost:3000"
      base_url = "http://#{host}/vendors"
      VendorMailer.new_vendor_email(self, base_url).deliver_now
  end
end
