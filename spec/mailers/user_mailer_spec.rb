require "rails_helper"

#Different tpe of test, without mailer
describe "Testing automated emails for requester " do
  #stating the requester for logging in
  let!(:user) {FactoryBot.create(:user, email: "user@sheffield.ac.uk",role: "Requester")}
  let!(:user2) {FactoryBot.create(:user, email: "user2@sheffield.ac.uk",role: "Admin")}

  #Logging in the user
  before { login_as user, scope: :user }
  
  specify "Checking once a request has been made an email is sent" do
    #Creating a new request 
    visit requests_path
    click_on 'New Request'
    check 'Budget already approved?'
    fill_in 'Budget Value (GBP)', with: '5000'
    fill_in 'Cost code', with: 'CC123'
    select 'CIC IT Services', from: 'Department / Faculty'
    fill_in 'Title', with: 'Test Title'
    fill_in 'Estimated Procurement Value (GBP) ', with: '3000'
    check 'Is this a renewal?'
    fill_in 'Key Information', with: 'Some key info'
    fill_in 'Known Providers', with: 'Provider A'
    select 'Tier 1: Strategic / High-Risk', from: 'Previous tier'
    select 'Goods', from: 'Requirement type'
    fill_in 'Required By Date', with: '25/12/2026'
    fill_in 'Social Value and Sustainability', with: 'This request has good sustainability practices'
    #Checking the email has been sent
    expect {
      click_on 'Submit Request'
    }.to change { ActionMailer::Base.deliveries.count }.by(1)
  end


end

describe "Testing automated emails for admin " do
  
  let!(:user) {FactoryBot.create(:user, email: "user8@sheffield.ac.uk",role: "Admin")}
  let!(:requester) {FactoryBot.create(:user, email: "user3@sheffield.ac.uk",role: "Requester")}
  let!(:procurement) {FactoryBot.create(:user, forename: "test", surname: "person",email: "user4@sheffield.ac.uk",role: "Procurement")}
  let!(:requestWithProcurement) {FactoryBot.create(:request, requester_id: requester.id, procurement_team_id: procurement.id, status: "TriageStarted")}
  let!(:request) {FactoryBot.create(:request, requester_id: requester.id)}


  #Logging in the user
  before { login_as user, scope: :user }

  specify "Checking once a procurement has been assigned" do
    #Creating a new request 
    visit requests_path
    visit '/requests/' + request.id.to_s + '/edit'
    select "#{procurement.forename} #{procurement.surname} (id:#{procurement.id})", from: 'Procurement member'
    #Checking the email has been sent
    expect {
      click_on 'Save Changes'
    }.to change { ActionMailer::Base.deliveries.count }.by(2)
  end
end

# describe "Testing automated emails related to requester" do
  
#   let!(:user) {FactoryBot.create(:user, email: "user7@sheffield.ac.uk",role: "Admin")}
#   let!(:requester) {FactoryBot.create(:user, email: "user8@sheffield.ac.uk",role: "Requester")}
#   let!(:procurement) {FactoryBot.create(:user, forename: "test", surname: "person",email: "user4@sheffield.ac.uk",role: "Procurement")}
#   let!(:requestWithProcurement) {FactoryBot.create(:request, requester_id: requester.id, procurement_team_id: procurement.id, status: "TriageStarted")}
#   let!(:requestWithProcurementTriage) {FactoryBot.create(:triage, request_id: requestWithProcurement.id, date_started: Time.now)}




#   before { login_as user, scope: :user }

#   specify "Checking requester gets an update when status has changed" do
#     #Creating a new request 
#     visit requests_path
#     visit '/requests/' + requestWithProcurement.id.to_s + '/triage/edit'
#     select 'Tier 1: Strategic / High-Risk', from: 'Risk tier'
#     fill_in 'Reason for risk tier', with: 'Your risk reason here'
#     select 'FullTender', from: "Procurement route"
#     check 'Proceed to Buy?'
#     fill_in 'Justification', with: 'Your buy reason'
#     #Checking the email has been sent
#     expect {
#       click_on 'Update Triage'
#     }.to change { ActionMailer::Base.deliveries.count }.by(1)
#   end
    
# end
