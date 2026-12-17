require 'rails_helper'

describe 'Managing Contracts' do
  let!(:requester) {FactoryBot.create(:user, email: "test_requester@sheffield.ac.uk",role: "Requester")}
  let!(:procurement) {FactoryBot.create(:user, email: "test_procurement@sheffield.ac.uk",role: "Procurement")}
  let!(:request) {FactoryBot.create(:request, requester_id: requester.id, procurement_team_id: procurement.id)}
  let!(:triage) { FactoryBot.create(:triage, request_id: request.id) }
  let!(:agreement) { FactoryBot.create(:agreement, request_id: request.id) }
  let!(:vendor) { FactoryBot.create(:vendor) }

  before {
    login_as procurement, scope: :user
  }

  specify 'I can add a contract' do
    visit request_path(request)

    click_on 'Create Contract'
    fill_in 'Contract title', with: 'Test Contract'
    fill_in 'Description', with: 'This is a test contract'
    select "Tier 3: Functional / Low-Risk", from: 'Tier'
    select vendor.name, from: 'Vendor'
    fill_in 'Start date', with: Date.today
    fill_in 'End date', with: Date.today + 1.year
    fill_in 'Social and sustainability', with: 'This contract has good sustainability practices'
    check 'Signed'
    fill_in 'Signing date', with: Date.today - 1.day
    click_on 'Create Contract'
    
    expect(page).to have_content 'Contract was sucessfully added.'
    expect(page).to have_content 'Test Contract'
    expect(page).to have_content 'This contract has good sustainability practices'
    expect(page).to have_content vendor.name
  end

  specify 'I cannot add an invalid contract' do
    visit request_path(request)
    click_on 'Create Contract'
    fill_in 'Contract title', with: ''
    fill_in 'Start date', with: ''
    click_on 'Create Contract'
    
    expect(page).to have_content "Title can't be blank"
    expect(page).to have_content "Start date can't be blank"
  end

  context 'with an existing contract' do
    let!(:contract) { FactoryBot.create(:contract, request_id: request.id, vendor_id: vendor.id) }

    specify 'I can view a contract' do
      visit request_path(request)
      click_on 'View Contract'

      expect(page).to have_content contract.title
      expect(page).to have_content contract.description
      expect(page).to have_content contract.start_date.strftime("%b %d, %Y")
    end

    specify 'I can edit a contract' do
      visit request_contract_path(request)
      click_on 'Edit Contract'
      fill_in 'Contract title', with: 'Updated Contract Title'
      fill_in 'End date', with: Date.today + 2.years
      click_on 'Update Contract'

      expect(page).to have_content 'Contract was successfully updated.'
      expect(page).to have_content 'Updated Contract Title'
      expect(page).to have_content (Date.today + 2.years).strftime("%b %d, %Y")
    end

    specify 'I cannot create a contract if one already exists' do
      visit new_request_contract_path(request)

      expect(page).to have_content 'Request already has a contract.'
      expect(current_path).to eq(request_path(request))
    end
  end

  context 'with a contract missing its request' do
    before do
      Contract.insert_all!([
        {
          title: 'Legacy Contract',
          description: 'Imported contract without a request',
          cost: 10000,
          start_date: Date.today,
          end_date: Date.today + 1.year,
          signed: false,
          date_last_checked: Date.today,
          social_and_sustianability: 'Imported sustainability note',
          tier: 1,
          vendor_id: vendor.id
        }
      ])
    end

    specify 'I can view the contracts index' do
      visit contracts_path

      expect(page).to have_content 'Legacy Contract'
    end
  end

  context 'without a triage or agreement' do
    let!(:request_without_triage_agreement) { FactoryBot.create(:request, requester_id: requester.id, procurement_team_id: procurement.id) }

    specify 'I cannot create a contract if there is no triage or agreement' do
      visit request_path(request_without_triage_agreement)
      expect(page).to_not have_content 'Create Contract'

      visit new_request_contract_path(request_without_triage_agreement)
      expect(page).to have_content 'Request must have a triage and agreement before creating a contract.'
      expect(current_path).to eq(request_path(request_without_triage_agreement))
    end
  end
end
