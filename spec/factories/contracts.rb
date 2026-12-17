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
FactoryBot.define do
  factory :contract do
    title { "Test Contract" }
    description { "This is a test contract" }
    cost { 10000 }
    start_date { Date.today }
    end_date { Date.today + 1.year }
    signed { false }
    date_last_checked { Date.today }
    social_and_sustianability { "This contract has good sustainability practices" }
    tier { 1 }
  end
end
