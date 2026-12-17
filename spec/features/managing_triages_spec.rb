require 'rails_helper'

describe 'Managing Triages' do
  let!(:requester) {FactoryBot.create(:user, email: "test_requester@sheffield.ac.uk",role: "Requester")}
  let!(:procurement) {FactoryBot.create(:user, email: "test_procurement@sheffield.ac.uk",role: "Procurement")}
  let!(:request) {FactoryBot.create(:request, requester_id: requester.id, procurement_team_id: procurement.id)}

  before {
    login_as procurement, scope: :user
  }

  specify 'I can triage a request' do
    visit '/requests'
    click_on 'Triage'
    select 'Tier 1: Strategic / High-Risk', from: 'Risk tier'
    fill_in 'Reason for risk tier', with: 'Reason for risk tier 1'
    select 'DirectAward', from: 'Procurement route'
    check 'Proceed to Buy?'
    fill_in 'Justification', with: 'Reason for buying'
    click_on 'Create Triage'
    
    expect(page).to have_content 'Request successfully triaged.'
    expect(page).to have_content 'DirectAward'
    expect(page).to have_content 'Reason for risk tier 1'
  end

  context 'with an existing triage' do
    let!(:triage) { FactoryBot.create(:triage, request_id: request.id) }

    specify 'I cannot triage a request that has already been triaged' do
      visit '/requests/'  + request.id.to_s
      expect(page).to_not have_content 'Start Triage'

      visit '/requests/' + request.id.to_s + '/triage/new'
      expect(current_path).to eq(request_path(request))
      expect(page).to have_content 'Request has already been triaged.'
    end

    specify 'I can view the triage details' do
      visit '/requests/' + request.id.to_s
      expect(page).to have_content triage.buy_not_buy_reason
      expect(page).to have_content triage.procurement_route
    end

    specify 'I can edit the triage details' do
      visit '/requests/' + request.id.to_s
      click_on 'Edit Triage'
      select 'Tier 2: Tactical / Medium-Risk', from: 'Risk tier'
      fill_in 'Reason for risk tier', with: 'Updated reason for risk tier 2'
      select 'FullTender', from: 'Procurement route'
      check 'Proceed to Buy?'
      fill_in 'Justification', with: 'Updated reason for buying'

      click_on 'Update Triage'
      expect(page).to have_content 'Triage was successfully updated'
      expect(page).to have_content 'FullTender'
      expect(page).to have_content 'Updated reason for risk tier 2'
    end

    specify 'I can delete the triage', js: true do
      visit '/requests/' + request.id.to_s
      accept_confirm do
        click_on 'Destroy Triage'
      end

      expect(page).to have_content 'Triage was successfully destroyed.'
      expect(page).to_not have_content triage.procurement_route
      expect(page).to have_content 'Start Triage'
    end
  end
end
