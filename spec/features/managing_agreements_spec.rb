require 'rails_helper'

describe 'Managing Agreements' do
  let!(:requester) {FactoryBot.create(:user, email: "test_requester@sheffield.ac.uk",role: "Requester")}
  let!(:procurement) {FactoryBot.create(:user, email: "test_procurement@sheffield.ac.uk",role: "Procurement")}
  let!(:request) {FactoryBot.create(:request, requester_id: requester.id, procurement_team_id: procurement.id)}
  let!(:triage) { FactoryBot.create(:triage, request_id: request.id) }

  before {
    login_as procurement, scope: :user
  }

  specify 'I can add an agreement' do
    visit '/requests'
    visit '/requests/' + request.id.to_s + '/agreement/new'
    check 'Approved by requester'
    fill_in 'Budget', with: 10000
    select 'APJ', from: 'Procurement route'
    fill_in 'Potential risks', with: 'Some associated risks'
    fill_in 'Timeline start', with: '25/12/2026'
    fill_in 'Timeline end', with: '25/01/2027'
    click_on 'Create Agreement'
    
    expect(page).to have_content 'Agreement was sucessfully added.'
    expect(page).to have_content 'APJ'
    expect(page).to have_content '£10,000'
  end

  context 'with an existing agreement' do
    let!(:agreement) { FactoryBot.create(:agreement, request_id: request.id) }
    specify 'I cannot add an agreement to a request that has already has one' do
      visit '/requests/'  + request.id.to_s
      expect(page).to_not have_content 'Add Agreement'

      visit '/requests/' + request.id.to_s + '/agreement/new'
      expect(current_path).to eq(request_path(request))
      expect(page).to have_content 'Request already has an agreement.'
    end

    specify 'I can view the agreement details' do
      visit '/requests/' + request.id.to_s
      expect(page).to have_content '£10,000'
      expect(page).to have_content agreement.risks
    end

    specify 'I can edit the agreement details' do
      visit '/requests/' + request.id.to_s
      click_on 'Edit Agreement'
      fill_in 'Budget', with: 560
      select 'RFQ', from: 'Procurement route'
      click_on 'Update Agreement'
          
      expect(page).to have_content 'Agreement was successfully updated.'
      expect(page).to have_content '£560'
      expect(page).to have_content 'RFQ'
    end

    specify 'I can delete the agreement', js: true do
      visit '/requests/' + request.id.to_s
      accept_confirm do
        click_link 'Destroy Agreement'
      end

      expect(page).to have_content 'Agreement was successfully destroyed.'
      expect(page).to_not have_content agreement.procurement_route
      expect(page).to have_content 'Add Agreement'
    end
  end
end
