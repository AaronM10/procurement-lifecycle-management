require "rails_helper"

describe "Testing admin features for users as an Admin", type: :feature do
  let(:password) { "Password123!" }
  let!(:user) {FactoryBot.create(:user, email: "user@sheffield.ac.uk",role: "Admin")}
  let!(:user2) {FactoryBot.create(:user,role:"Requester", 
    email: "user2@sheffield.ac.uk",
    password: password, 
    password_confirmation: password,
    forename: "Aaron",
    surname: "Mojica",)
  }

  before { login_as user, scope: :user }

  specify "Checking the admin is able to go to the users page" do
   
    visit users_path
    expect(page).to have_content("Aaron")
  end

  specify "Checking the role of a user can be modifed" do
    
    visit users_path
    within(:css, 'table') { expect(page).to have_content 'Aaron' }
    click_on 'Edit'
    select 'Procurement', from: 'Role'
    click_on 'Save'
    within(:css, 'table') { expect(page).to have_content 'procurement' }
  end

  specify "Showing/Viewing a current user details " do
    
    visit user_path(user2)
    expect(page).to have_field('Forename', with: 'Aaron', readonly: true)
    expect(page).to have_field('Surname', with: 'Mojica', readonly: true)
    expect(page).to have_field('Email', with: 'user2@sheffield.ac.uk', readonly: true)
    expect(page).to have_field('Role', with: 'Requester', readonly: true)
  end
end

describe "Testing admin features for users as not an Admin", type: :feature do
  let(:password) { "Password123!" }
  let!(:user) {FactoryBot.create(:user, email: "user@sheffield.ac.uk",role: "Requester")}
  let!(:user2) {FactoryBot.create(:user,role:"Requester", 
    email: "user2@sheffield.ac.uk",
    password: password, 
    password_confirmation:password,
    forename: "Aaron",
    surname: "Mojica",)}
  before { login_as user, scope: :user }
  specify "Checking the requester isn't able to go to the users page" do
    visit users_path
    expect(page.status_code).to eq(403)
  end
end

