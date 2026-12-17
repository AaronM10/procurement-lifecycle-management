require "rails_helper"

RSpec.describe "User sessions", type: :request do
  let(:password) { "Password123!" }
  let(:user) { create(:user, password: password, password_confirmation: password) }

  it "renders the login page" do
    get "/users/sign_in"

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Sign in")
    expect(response.body).to include("Must be a valid @sheffield.ac.uk address")
    expect(response.body).to include("Remember me")
  end

  it "signs the user in and redirects to the requester requests page" do
    post user_session_path, params: {
      user: {
        email: user.email,
        password: password
      }
    }

    expect(response).to redirect_to(requests_path)
  end

  it "signs the demo admin in with the shared demo password" do
    create(
      :user,
      email: "admin@sheffield.ac.uk",
      role: "Admin",
      password: "Password1234",
      password_confirmation: "Password1234"
    )

    post user_session_path, params: {
      user: {
        email: "admin@sheffield.ac.uk",
        password: "Password1234"
      }
    }

    expect(response).to redirect_to(admin_dashboard_path)
  end

  it "signs in when forgery protection is enabled" do
    original_forgery_protection = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true
    get new_user_session_path
    authenticity_token = response.body.match(/name="authenticity_token" value="([^"]+)"/)[1]

    post user_session_path, params: {
      authenticity_token: authenticity_token,
      user: {
        email: user.email,
        password: password
      }
    }

    expect(response).to redirect_to(requests_path)
  ensure
    ActionController::Base.allow_forgery_protection = original_forgery_protection
  end

  it "shows a clear error when login fails" do
    post user_session_path, params: {
      user: {
        email: user.email,
        password: "WrongPassword123!"
      }
    }

    expect(response.body).to include("Invalid University email address or password.")
  end

  it "logs the user out and redirects to the login page" do
    sign_in user

    delete destroy_user_session_path

    expect(response).to redirect_to(new_user_session_path)
  end

  it "redirects signed out root requests to the login page" do
    get root_path

    expect(response).to redirect_to(new_user_session_path)
  end

  it "redirects signed in root requests to the dashboard" do
    sign_in user

    get root_path

    expect(response).to redirect_to(dashboard_path)
  end
end
