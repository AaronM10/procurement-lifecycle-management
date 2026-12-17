# == Schema Information
#
# Table name: triages
#
#  id                 :bigint           not null, primary key
#  buy                :boolean
#  buy_not_buy_reason :string
#  date_completed     :datetime
#  date_started       :datetime
#  procurement_route  :enum
#  risk_reason        :string
#  risk_tier          :integer
#  request_id         :integer
#
FactoryBot.define do
  factory :triage do
    buy { true }
    buy_not_buy_reason { 'Test buy reason' }
    date_started { DateTime.now - 1.day }
    procurement_route { 'FullTender' }
    risk_reason { 'Test risk reason' }
    risk_tier { 1 }
  end
end
