require "rails_helper"

RSpec.describe "Authentication flow", type: :feature do
  let(:password) { "Password123!" }

  it "redirects guests to the login page when they visit a protected route" do
    visit dashboard_path

    expect(page).to have_current_path(new_user_session_path)
  end

  it "lets a requester sign in from the root redirect and log out", js: true do
    user = create(:user, role: "Requester", password: password, password_confirmation: password)

    visit root_path
    fill_in "Email", with: user.email
    fill_in "login_password", with: password
    click_button "Sign in"

    expect(page).to have_content("Requester Dashboard")
    expect(page).to have_content(user.email)
    click_button "Sign Out"
    expect(page).to have_current_path(new_user_session_path)
  end

  it "sends procurement staff to the procurement dashboard after login" do
    user = create(:user, role: "Procurement", password: password, password_confirmation: password)

    visit new_user_session_path
    fill_in "Email", with: user.email
    fill_in "login_password", with: password
    click_button "Sign in"

    expect(page).to have_content("Procurement Dashboard")
  end

  it "sends admins to the admin dashboard after login" do
    user = create(:user, role: "Admin", password: password, password_confirmation: password)

    visit new_user_session_path
    fill_in "Email", with: user.email
    fill_in "login_password", with: password
    click_button "Sign in"

    expect(page).to have_content("Admin Dashboard")
  end
end
