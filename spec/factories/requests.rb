# == Schema Information
#
# Table name: requests
#
#  id                              :bigint           not null, primary key
#  budget_approved                 :boolean
#  budget_value                    :integer
#  cost_code                       :string
#  date_completed                  :datetime
#  date_required_by                :datetime
#  date_submitted                  :datetime
#  department_name                 :string
#  estimated_procurement_value     :integer
#  is_renewal                      :boolean
#  key_information                 :string
#  known_providers                 :string
#  previous_tier                   :integer
#  requirement_type                :enum             default("Goods")
#  social_value_and_sustainability :string
#  status                          :enum
#  title                           :string
#  procurement_team_id             :integer
#  requester_id                    :integer
#
FactoryBot.define do

  factory :request do
  
    association :requester, factory: :user
    association :procurement_member, factory: :user

    budget_approved { true }
    budget_value { 1000 }
    cost_code { 'CC123' }
    date_required_by { DateTime.now + 30.days }
    date_submitted { DateTime.now }
    department_name { 'CIC IT Services' }
    title { 'Test title' }
    estimated_procurement_value { 500 }
    is_renewal { false }
    key_information { 'Some key info' }
    known_providers { 'Provider A' }
    previous_tier { 1 }
    requirement_type { 'Goods' }
    social_value_and_sustainability { 'Some sustainability info' }
    status { 'Recieved' }

  end
end
