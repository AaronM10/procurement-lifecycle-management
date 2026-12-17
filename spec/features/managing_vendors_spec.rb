require 'rails_helper'

describe 'Managing Vendors' do
  let!(:procurement) {FactoryBot.create(:user, email: "test_procurement@sheffield.ac.uk",role: "Procurement")}

  before {
    login_as procurement, scope: :user
  }

  specify 'I can add a vendor' do
    visit '/vendors'
    click_on 'New Vendor'
    fill_in 'Vendor Name', with: 'Test Vendor'
    select 'It', from: 'Category'
    fill_in 'Supplier Notes', with: 'This vendor is for testing'
    fill_in 'Email', with: 'test@vendor.com'
    fill_in 'Phone', with: '+441234567890'
    fill_in 'Address', with: '123 Test Street, Test County, TC1 2AB'
    click_on 'Create Vendor'

    expect(page).to have_content 'Vendor was successfully created.'
    expect(page).to have_content 'Test Vendor'
  end

  specify 'I cannot add a vendor with invalid details' do
    visit '/vendors'
    click_on 'New Vendor'
    fill_in 'Vendor Name', with: ""
    fill_in 'Phone Number', with: "123"
    click_on 'Create Vendor'

    expect(page).to have_content "Name can't be blank"
    expect(page).to have_content "Phone number is invalid"
    expect(page).to have_content "Email is invalid"
  end

    context 'with an existing vendor' do
    let!(:vendor) { FactoryBot.create(:vendor, name: 'Existing Vendor') }

    specify 'I can view the vendor details' do
      visit vendor_path(vendor)
      expect(page).to have_content 'Existing Vendor'
      expect(page).to have_content vendor.email
      expect(page).to have_content vendor.description
    end

    specify 'I can edit the vendor details' do
      visit '/vendors'
      click_on 'edit'
      fill_in 'Vendor Name', with: 'Updated Vendor Name'
      click_on 'Save Changes'

      expect(page).to have_content 'Vendor was successfully updated.'
      expect(page).to have_content 'Updated Vendor Name'
    end

    specify 'I can delete the vendor', js: true do
      visit '/vendors'
      accept_confirm do
        click_on 'Destroy'
      end

      expect(page).to have_content 'Vendor was successfully destroyed.'
      expect(page).to_not have_content 'Existing Vendor'
    end
  end
end
