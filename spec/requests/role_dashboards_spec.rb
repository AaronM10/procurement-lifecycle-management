require "rails_helper"

RSpec.describe "Role dashboards", type: :request do
  let(:password) { "Password123!" }

  it "redirects requesters to the requester dashboard after login" do
    user = create(:user, role: "Requester", password: password, password_confirmation: password)

    post user_session_path, params: { user: { email: user.email, password: password } }

    expect(response).to redirect_to(requests_path)
  end

  it "redirects procurement staff to the procurement dashboard after login" do
    user = create(:user, role: "Procurement", password: password, password_confirmation: password)

    post user_session_path, params: { user: { email: user.email, password: password } }

    expect(response).to redirect_to(procurement_dashboard_path)
  end

  it "redirects admins to the admin dashboard after login" do
    user = create(:user, role: "Admin", password: password, password_confirmation: password)

    post user_session_path, params: { user: { email: user.email, password: password } }

    expect(response).to redirect_to(admin_dashboard_path)
  end

  it "blocks a requester from visiting the admin dashboard" do
    user = create(:user, role: "Requester", password: password, password_confirmation: password)
    sign_in user

    get admin_dashboard_path

    expect(response).to redirect_to(dashboard_path)
  end

  it "redirects the shared dashboard route to the signed in user's role page" do
    user = create(:user, role: "Procurement", password: password, password_confirmation: password)
    sign_in user

    get dashboard_path

    expect(response).to redirect_to(procurement_dashboard_path)
  end
end
