# == Schema Information
#
# Table name: contracts
#
#  id                        :bigint           not null, primary key
#  cost                      :integer
#  date_last_checked         :datetime
#  description               :string
#  end_date                  :datetime
#  signed                    :boolean
#  signing_date              :datetime
#  social_and_sustianability :string
#  start_date                :datetime
#  tier                      :integer
#  title                     :string
#  request_id                :integer
#  vendor_id                 :integer
#
class Contract < ApplicationRecord

  after_create_commit :sending_contract_email_checkup_date, :sending_contract_created_email

  #Links contract to the inital request and vendor
  belongs_to :request, foreign_key: "request_id"
  belongs_to :vendor, foreign_key: "vendor_id"

  # Validation
  validates :title, :vendor_id, :start_date, presence: true
  validates :tier, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 3 }
  validates :end_date, comparison: {greater_than: :start_date, message: "must be after start date" }
  private

  #Sending an email in a certain time frame based on tier
  def sending_contract_email_checkup_date

    
     if tier == 1 then
        timeline = (start_date + (3.months - 1.week))
     elsif tier == 2 then
        timeline = (start_date + (6.months - 1.week))
     elsif tier == 3 then
        timeline = (start_date + (1.years - 1.week))
     end
     host = Rails.env.production? ? "app.example.com" : "localhost:3000"
     base_url = "http://#{host}/contracts"
     ContractsMailer.contract_review(request,base_url).deliver_later(wait_until: timeline)
  end

  def sending_contract_created_email
    host = Rails.env.production? ? "app.example.com" : "localhost:3000"
    base_url = "http://#{host}/requests"
    ContractsMailer.contract_approved(request,base_url).deliver_now
  end
end
