require "rails_helper"

RSpec.describe Users::CasSessionsController, type: :controller do
  before do
    request.env["devise.mapping"] = Devise.mappings[:user]
    RackCAS.config.server_url = "https://login.shef.ac.uk/cas"
  end

  it "starts SSO without forcing renewed credentials by default" do
    get :new

    expect(response).to redirect_to(%r{\Ahttps://login\.shef\.ac\.uk/cas/login\?})
    expect(response.location).not_to include("renew=true")
  end

  it "forces renewed CAS credentials after an SSO logout" do
    cookies.signed[:force_cas_renew] = "1"

    get :new

    expect(response).to redirect_to(%r{\Ahttps://login\.shef\.ac\.uk/cas/login\?})
    expect(response.location).to include("renew=true")
  end
end
