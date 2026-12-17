# == Schema Information
#
# Table name: agreements
#
#  id                    :bigint           not null, primary key
#  approved_by_requester :boolean
#  budget                :integer
#  date_agreed           :datetime
#  procurement_route     :enum
#  risks                 :string
#  timeline_end          :datetime
#  timeline_start        :datetime
#  request_id            :integer
#
FactoryBot.define do
  factory :agreement do
    approved_by_requester { true }
    budget { 10000 }
    date_agreed { DateTime.now }
    procurement_route { 'DirectAward' }
    risks { 'Test risks' }
    timeline_start { DateTime.now + 1.day }
    timeline_end { DateTime.now + 30.days }
  end
end
