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
require 'rails_helper'

RSpec.describe Triage, type: :model do
  describe "validations" do
    it "is valid with all fields filled" do
      request = create(:request)
      expect(build(:triage, request: request)).to be_valid
    end

    it "rejects no request" do
      expect(build(:triage)).not_to be_valid
    end

    it "rejects non-existent risk tier" do
      request = create(:request)
      triage = build(:triage, request: request, risk_tier: 5)

      expect(triage).not_to be_valid
      expect(triage.errors[:risk_tier]).to include("must be less than or equal to 3")
    end
  end

  describe "Calculation of triage KPI's" do
    #Defining the users for the requests
    let!(:requester) {FactoryBot.create(:user, email: "test_requester@sheffield.ac.uk",role: "Requester")}
    let!(:procurement) {FactoryBot.create(:user, email: "test_procurement@sheffield.ac.uk",role: "Procurement")}
    let!(:procurement2) {FactoryBot.create(:user, email: "test_procurement2@sheffield.ac.uk",role: "Procurement")}
    it "KPI is 0 when triage hasn't been completed" do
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

        average_days = Triage.getting_average_days
        expect(average_days).to eq(0)
    end
    
    it "KPI by procurement member" do
      request2 = FactoryBot.create(:request,
        requester_id: requester.id,
        procurement_team_id: procurement.id,
        date_submitted: 3.months.ago,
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
        status: "Complete"
      )
      
      triage3 = FactoryBot.create(:triage,
        request_id: request3.id,
        date_started: 8.months.ago,
        date_completed: 7.months.ago 
      )

      average_days_for_procurement_1 = Triage.getting_average_days_for_procurement(procurement.id)
      average_days_for_procurement_2 = Triage.getting_average_days_for_procurement(procurement2.id)
      expect(average_days_for_procurement_1).to eq(20)
      expect(average_days_for_procurement_2).to eq(30)
    end

    it "KPI overall (for every triage)" do
      request4 = FactoryBot.create(:request,
        requester_id: requester.id,
        procurement_team_id: procurement.id,
        date_submitted: 3.months.ago,
        status: "Complete"
      )
    
      triage4 = FactoryBot.create(:triage,
        request_id: request4.id,
        date_started: 1.months.ago,
        date_completed: 10.days.ago
      )

    
      request5 = FactoryBot.create(:request,
        requester_id: requester.id,
        procurement_team_id: procurement2.id,
        date_submitted: 1.years.ago,
        status: "Complete"
      )
      
      triage4 = FactoryBot.create(:triage,
        request_id: request5.id,
        date_started: 8.months.ago,
        date_completed: 7.months.ago 
      )

      average_days_overall = Triage.getting_average_days
      expect(average_days_overall).to be > 0
    end

    it "KPI for a certain month and certain procurement member (no triages)" do
      request6 = FactoryBot.create(:request,
        requester_id: requester.id,
        procurement_team_id: procurement.id,
        date_submitted: 3.months.ago,
        status: "Complete"
      )
    
      triage6 = FactoryBot.create(:triage,
        request_id: request6.id,
        date_started: 1.months.ago,
        date_completed: 10.days.ago
      )
      
      average_days_month_and_procurement = Triage.getting_average_days_by_month(1,2026,procurement.id)

      expect(average_days_month_and_procurement).to eq(0)
    end
  end
end
