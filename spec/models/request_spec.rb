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
require 'rails_helper'

RSpec.describe Request, type: :model do
  describe "validations" do
    it "is valid with all fields filled" do
      expect(build(:request)).to be_valid
    end

    it "rejects empty title" do
      request = build(:request, title: "")

      expect(request).not_to be_valid
      expect(request.errors[:title]).to include("can't be blank")
    end

    it "enforces date required to be after today" do
      request = build(:request, date_required_by: Date.yesterday)

      expect(request).not_to be_valid
      expect(request.errors[:date_required_by]).to include("cannot be before today")
    end

    it "enforces social value and sustainability to be at least 5 characters" do
      request = build(:request, social_value_and_sustainability: "None")

      expect(request).not_to be_valid
      expect(request.errors[:social_value_and_sustainability]).to include("is too short (minimum is 5 characters)")
    end  
  end

  describe "calculations of KPIs" do
    let!(:requester) {FactoryBot.create(:user, email: "test_requester@sheffield.ac.uk",role: "Requester")}
    let!(:procurement) {FactoryBot.create(:user, email: "test_procurement@sheffield.ac.uk",role: "Procurement")}
    let!(:procurement2) {FactoryBot.create(:user, email: "test_procurement2@sheffield.ac.uk",role: "Procurement")}
    

    it "Calculating the average time for non completed requests" do
        request1 = FactoryBot.create(:request,
          requester_id: requester.id,
          procurement_team_id: procurement.id,
          date_submitted: 2.months.ago,
          status: "TriageStarted"
        )
  
        triage1 = FactoryBot.create(:triage,
          request_id: request1.id,
          date_started: 1.months.ago,
        )
      #For contract completion KPI
      actual_days = Request.getting_average_days
      expect(actual_days).to eq(0)
    end

    it "Calcaultes the average time for all requests completed" do
      
      request2 = FactoryBot.create(:request,
        requester_id: requester.id,
        procurement_team_id: procurement2.id,
        date_submitted: 3.months.ago,
        date_completed: 1.months.ago,
        status: "Complete"
      )
    
      triage2 = FactoryBot.create(:triage,
        request_id: request2.id,
        date_started: 1.months.ago,
        date_completed: 10.days.ago
      )

    
      request3 = FactoryBot.create(:request,
        requester_id: requester.id,
        procurement_team_id: procurement2.id,
        date_submitted: 1.years.ago,
        date_completed: 6.months.ago,
        status: "Complete"
      )
      
      triage3 = FactoryBot.create(:triage,
        request_id: request3.id,
        date_started: 8.months.ago,
        date_completed: 7.months.ago 
      )
      actual_days = Request.getting_average_days
      expect(actual_days).to be_within(10).of(120)
    end

    it "Calculates the average time for all requests completed" do
      
      request2 = FactoryBot.create(:request,
        requester_id: requester.id,
        procurement_team_id: procurement.id,
        date_submitted: 3.months.ago,
        date_completed: 1.months.ago,
        status: "Complete"
      )
    
      triage2 = FactoryBot.create(:triage,
        request_id: request2.id,
        date_started: 1.months.ago,
        date_completed: 10.days.ago
      )

    
      request3 = FactoryBot.create(:request,
        requester_id: requester.id,
        procurement_team_id: procurement2.id,
        date_submitted: 1.years.ago,
        date_completed: 6.months.ago,
        status: "Complete"
      )
      
      triage3 = FactoryBot.create(:triage,
        request_id: request3.id,
        date_started: 8.months.ago,
        date_completed: 7.months.ago 
      )
      actual_days = Request.getting_average_days
      actual_days_procurement2 = Request.getting_average_days_for_procurement(procurement2.id)
      expect(actual_days).to be_within(10).of(120)
      expect(actual_days_procurement2).to be_within(10).of(180)
    end

     it "Calculates the average time for month and year" do
      
      request2 = FactoryBot.create(:request,
        requester_id: requester.id,
        procurement_team_id: procurement.id,
        date_submitted: 3.months.ago,
        date_completed: 1.months.ago,
        status: "Complete"
      )
    
      triage2 = FactoryBot.create(:triage,
        request_id: request2.id,
        date_started: 1.months.ago,
        date_completed: 10.days.ago
      )

    
      request3 = FactoryBot.create(:request,
        requester_id: requester.id,
        procurement_team_id: procurement2.id,
        date_submitted: 1.years.ago,
        date_completed: 6.months.ago,
        status: "Complete"
      )
      
      triage3 = FactoryBot.create(:triage,
        request_id: request3.id,
        date_started: 8.months.ago,
        date_completed: 7.months.ago 
      )
      actual_days_by_month = Request.getting_average_days_by_month(3.months.ago.month,2026)
      actual_days_by_year = Request.getting_average_days_for_year(2025)
      expect(actual_days_by_month).to be_within(10).of(60)
      expect(actual_days_by_year[1]).to be_within(10).of(180)
    end

  end
end
