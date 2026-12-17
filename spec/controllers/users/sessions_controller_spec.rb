require "rails_helper"

RSpec.describe Users::SessionsController, type: :controller do
  before do
    request.env["devise.mapping"] = Devise.mappings[:user]
  end

  let(:user) { create(:user) }

  it "redirects normal login sessions to the local login page on sign out" do
    sign_in user

    delete :destroy

    expect(response).to redirect_to(new_user_session_path)
  end

  it "redirects SSO sessions to the local login page on sign out" do
    sign_in user
    session[:authenticated_via_sso] = true

    delete :destroy

    expect(response).to redirect_to(new_user_session_path)
    expect(cookies[:force_cas_renew]).to be_present
  end

  it "uses the deployed demo sign in URL after SSO sign out" do
    allow(controller).to receive(:deployed_environment?).and_return(true)
    allow(controller).to receive(:deployed_url_options).and_return(
      host: "app.example.com",
      protocol: "https"
    )
    sign_in user
    session[:authenticated_via_sso] = true

    delete :destroy

    expect(response).to redirect_to(
      "https://app.example.com/users/sign_in"
    )
  end
end
