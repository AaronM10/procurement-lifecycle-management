require "rails_helper"

RSpec.describe "Viewing KPIS on dashboard", type: :request do
  let(:password) { "Password123!" }
  let(:admin) do
    create(:user,
      role: "Admin",
      email: "admin@sheffield.ac.uk",
      password: password,
      password_confirmation: password)
  end

  let!(:requester) {FactoryBot.create(:user, email: "test_requester@sheffield.ac.uk",role: "Requester")}
  let!(:procurement) {FactoryBot.create(:user, email: "test_procurement@sheffield.ac.uk",role: "Procurement")}
  let!(:procurement2) {FactoryBot.create(:user, email: "test_procurement2@sheffield.ac.uk",role: "Procurement")}

  before do
    sign_in admin
  end

  #For contract completion KPI
  let!(:contract_request) do
    FactoryBot.create(:request,
      requester_id: requester.id,
      procurement_team_id: procurement.id,
      date_submitted: 1.months.ago,
      date_completed: 3.months.from_now,
      status: "Complete"
    )
  end

  let!(:triage_contract) do
    FactoryBot.create(:triage,
      request_id: contract_request.id,
      date_started: 1.months.ago,
      date_completed: 10.days.from_now
    )
  end

  let!(:triage_request) do
    FactoryBot.create(:request,
      requester_id: requester.id,
      procurement_team_id: procurement2.id,
      date_submitted: (3.months + 10.days).ago,
      date_required_by: 30.days.from_now,
      status: "TriageStarted",
    )
  end

  let!(:triage) do
    FactoryBot.create(:triage,
      request_id: triage_request.id,
      date_started: 3.months.ago,
      date_completed: 10.days.from_now
    )
  end

  it "Viewing KPI option" do
    visit dashboard_path
    expect(page).to have_content 'Average Processing Time'
  end

  it "Viewing average triage timeline of contract" do
    visit dashboard_path
    expect(page).to have_content '122.0'
  end

  it "Viewing average triage timeline of triage" do
    visit dashboard_path
    expect(page).to have_content '69.5'
  end

end
