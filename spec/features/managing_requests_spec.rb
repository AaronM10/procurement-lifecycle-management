require 'rails_helper'
#Requester tests
describe 'Requester requests actions' do
  let!(:user) {FactoryBot.create(:user, email: "user@sheffield.ac.uk",role: "Requester")}
  let!(:user2) {FactoryBot.create(:user, email: "user20@sheffield.ac.uk",role: "Procurement")}
  before { login_as user, scope: :user }
  let!(:request) {FactoryBot.create(:request,requester_id: user.id, procurement_team_id: user2.id)}
  specify 'I can add a request' do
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
    click_on 'Submit Request'

    expect(page).to have_content 'Request was successfully created.'
    within(:css, 'table') { expect(page).to have_content 'Test Title' }
  end
  
  specify 'No edit option on default page' do
    visit requests_path
    expect(page).to_not have_content 'Edit'
  end
  specify 'Forbidden from going to edit page' do
    visit edit_request_path(request.id)
    expect(page).to have_content "You are not authorized to access that page."
  end
end


#Procurement tests
describe 'Procurement requests actions' do
  let!(:user) {FactoryBot.create(:user, role: "Procurement")}
  let!(:user2) {FactoryBot.create(:user,email: "requester.address@sheffield.ac.uk", role: "Requester")}
  before { login_as user, scope: :user }
  let!(:request) {FactoryBot.create(:request,requester_id: user2.id, procurement_team_id: user.id)}
  specify 'I can edit a request' do
    visit requests_path
    click_on 'Edit'
    fill_in 'Title', with: 'New test title'
    click_on 'Save'
    within(:css, 'table') { expect(page).to have_content 'New test title' }
  end
end

describe 'Testing generic options' do
  let!(:user) {FactoryBot.create(:user, email: "user@sheffield.ac.uk",role: "Requester")}
  let!(:user2) {FactoryBot.create(:user, email: "user2@sheffield.ac.uk",role: "Procurement")}
  let!(:user3) {FactoryBot.create(:user, email: "user3@sheffield.ac.uk",role: "Requester")}
  before { login_as user2, scope: :user }
  let!(:request) {FactoryBot.create(:request,title: "Something to do with laptops",
        requester_id: user.id, procurement_team_id: user2.id, status: "AwaitingAgreement")}
  let!(:request2) {FactoryBot.create(:request,title: "Something to do with climbing",
        requester_id: user3.id, procurement_team_id: user2.id,status:"TriageStarted")}
  let!(:request3) {FactoryBot.create(:request,title: "Something to do with climbing again",
        requester_id: user3.id, procurement_team_id: user2.id,status:"Complete")}

  specify 'I can search via status ' do
    visit requests_path
    select 'Awaiting agreement', from: 'search_status'
    click_on 'Filter View'
    within(:css, 'table') { expect(page).to have_content 'Something to do with laptops' }
    within(:css, 'table') { expect(page).to_not have_content 'Something to do with climbing' }
  end

  specify 'I can search via title ' do
    visit requests_path
    fill_in 'search_title', with: 'climbing'
    click_on 'Filter View'
    within(:css, 'table') { expect(page).to have_content 'Something to do with climbing' }
    within(:css, 'table') { expect(page).to_not have_content 'Something to do with laptops' }
  end

  specify 'I can search via title and status' do
    visit requests_path
    fill_in 'search_title', with: 'climbing'
    select 'Complete', from: 'search_status'
    click_on 'Filter View'
    within(:css, 'table') { expect(page).to have_content 'Something to do with climbing again' }
    within(:css, 'table') { expect(page).to_not have_content 'Something to do with laptops' }
  end
end

context 'As an admin' do
  let!(:admin) {FactoryBot.create(:user, email: "admin@sheffield.ac.uk", role: "Admin")}
  before { login_as admin, scope: :user }
  let!(:user) {FactoryBot.create(:user, email: "user@sheffield.ac.uk",role: "Requester")}
  let!(:user2) {FactoryBot.create(:user, email: "user2@sheffield.ac.uk",role: "Procurement")}
  let!(:request) {FactoryBot.create(:request, title: "req1", requester_id: user.id, procurement_team_id: user2.id)}
  let!(:request2) {FactoryBot.create(:request, title: "req2", requester_id: user.id, procurement_team_id: user2.id)}

  specify 'I can see all requests' do
    visit requests_path
    within(:css, 'table') { expect(page).to have_content 'req1' }
    within(:css, 'table') { expect(page).to have_content 'req2' }
  end

  specify 'I can search via title ' do
    visit requests_path
    fill_in 'search_title', with: 'req1'
    click_on 'Filter View'
    within(:css, 'table') { expect(page).to have_content 'req1' }
    within(:css, 'table') { expect(page).to_not have_content 'req2' }
  end
end

describe 'Checking security' do
  specify "My HTML in sanitised to avoid XSS attacks", js: true do
    user = FactoryBot.create(:user, email: 'user@sheffield.ac.uk', role: "Requester")
    login_as user, scope: :user

    visit new_request_path
    expected_current_host = current_host

    check 'Budget already approved?'
    fill_in 'Budget Value (GBP)', with: 5000
    fill_in 'Cost code', with: 'CC123'
    select 'CIC IT Services', from: 'Department / Faculty'
    fill_in 'Title', with: "<h1>Test Title</h1>
                              <script>
                                (function() {
                                  window.location.replace('http://api.rubyonrails.org/classes/ActionView/Helpers/SanitizeHelper.html');
                                })();
                              </script>"
    fill_in 'Estimated Procurement Value (GBP) ', with: 3000
    check 'Is this a renewal?'
    fill_in 'Required By Date', with: '25/12/2026'
    fill_in 'Key Information', with: 'Some key info'
    fill_in 'Known Providers', with: 'Provider A'
    fill_in 'Social Value and Sustainability', with: 'This request has good sustainability practices'
    select '1', from: 'Previous tier'
    select 'Goods', from: 'Requirement type'
    click_button 'Submit Request'
    visit request_path(Request.last)

    expect(current_host).to eq expected_current_host
    expect(page).to have_content 'Test Title'
  end
  
  describe "another user has a request" do
    let!(:requester1) {FactoryBot.create(:user, email: "user@sheffield.ac.uk",role: "Requester")}
    let!(:requester2) {FactoryBot.create(:user, email: "user2@sheffield.ac.uk",role: "Requester")}
    let!(:procurement) {FactoryBot.create(:user, email: "user3@sheffield.ac.uk",role: "Procurement")}
    before { login_as requester2, scope: :user }
    let!(:request) {FactoryBot.create(:request,requester_id: requester1.id, procurement_team_id: procurement.id)}

    specify "I cannot access it" do
      visit request_path(request.id)
      expect(page).to have_content 'You do not have permission to view this request'
    end
  end
end
