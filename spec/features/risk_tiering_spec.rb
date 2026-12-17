require 'rails_helper'

describe 'Risk Tiering' do
  let!(:requester) {FactoryBot.create(:user, email: "test_requester@sheffield.ac.uk",role: "Requester")}
  let!(:procurement) {FactoryBot.create(:user, email: "test_procurement@sheffield.ac.uk",role: "Procurement")}
  let!(:request) {FactoryBot.create(:request, requester_id: requester.id, procurement_team_id: procurement.id)}

  before {
    login_as procurement, scope: :user
  }

  specify 'I can calculate a risk tier' do
    visit risk_tiering_path

    choose "data_security_1"
    choose "business_continuity_2"
    choose "reputational_risk_3"
    choose "responsible_procurement_2"
    choose "financial_viability_3"
    click_on 'Calculate Risk Tier'

    expect(page).to have_content 'Result: Tier 3: Functional / Low-Risk'
  end

  specify 'I cannot calculate a risk tier with no answers' do
    visit risk_tiering_path
    click_on 'Calculate Risk Tier'

    expect(page).to have_content 'Please answer all questions to calculate the risk tier.'
  end

  specify 'I can automatically fill in the risk tier when triaging a request' do
    visit new_request_triage_path(request)
    select 'Tier 3: Functional / Low-Risk', from: 'Risk tier'
    click_on 'Help calculating risk tier'

    choose "data_security_3"
    choose "business_continuity_3"
    choose "reputational_risk_4"
    choose "responsible_procurement_3"
    choose "financial_viability_5"
    click_on 'Calculate Risk Tier'
    expect(page).to have_content 'Result: Tier 1: Strategic / High-Risk'

    click_on 'Back to Triage with This Tier'
    expect(page).to have_select('Risk tier', selected: 'Tier 1: Strategic / High-Risk')
  end

  context 'when triage has already started' do
    let!(:triage) {FactoryBot.create(:triage, request_id: request.id, risk_tier: 1)}

    specify 'I can automatically fill in the risk tier when triaging a request' do
      visit edit_request_triage_path(request)
      click_on 'Help calculating risk tier'

      choose "data_security_3"
      choose "business_continuity_3"
      choose "reputational_risk_4"
      choose "responsible_procurement_4"
      choose "financial_viability_4"
      click_on 'Calculate Risk Tier'
      expect(page).to have_content 'Result: Tier 2: Tactical / Medium-Risk'

      click_on 'Back to Triage with This Tier'
      expect(page).to have_select('Risk tier', selected: 'Tier 2: Tactical / Medium-Risk')
    end
  end
end
