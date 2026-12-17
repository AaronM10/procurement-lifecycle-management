require "rails_helper"

RSpec.describe "Protected pages", type: :request do
  let(:password) { "Password123!" }
  let(:user) { create(:user, password: password, password_confirmation: password) }

  
  it "redirects guests from the root path to the login page" do
    get root_path

    expect(response).to redirect_to(new_user_session_path)
  end

  it "redirects guests to the login page for dashboard access" do
    get dashboard_path

    expect(response).to redirect_to(new_user_session_path)
  end

  # Log out after each test
  after { logout(:user) }

  it "does not render a guest home page" do
    get root_path
    expect(response).to redirect_to(new_user_session_path)
  end

  it "redirects signed in requester users from the dashboard hub to their requests" do
    sign_in user
    get dashboard_path
    expect(response).to redirect_to(requests_path)
  end

  it "redirects signed in users from the root path to the dashboard" do
    sign_in user

    get root_path

    expect(response).to redirect_to(dashboard_path)
  end

  it "redirects requester users to their requests page after login" do
    get dashboard_path

    post user_session_path, params: {
      user: {
        email: user.email,
        password: password
      }
    }

    expect(response).to redirect_to(requests_path)
  end


  it "blocks dashboard access again after logout" do
    sign_in user
    delete destroy_user_session_path

    get dashboard_path

    expect(response).to redirect_to(new_user_session_path)
  end
end
