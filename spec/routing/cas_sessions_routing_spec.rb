require "rails_helper"

RSpec.describe "CAS session routing", type: :routing do
  it "routes the CAS login entry point through the app controller" do
    expect(get: "/users/sso").to route_to("users/cas_sessions#new")
  end

  it "routes the CAS service callback through the app controller" do
    expect(get: "/users/service").to route_to("users/cas_sessions#service")
  end
end
