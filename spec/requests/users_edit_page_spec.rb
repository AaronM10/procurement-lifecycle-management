require "rails_helper"

RSpec.describe "Users edit page", type: :request do
  let(:password) { "Password123!" }
  let(:admin) do
    create(:user,
      role: "Admin",
      email: "admin@sheffield.ac.uk",
      password: password,
      password_confirmation: password)
  end
  let(:target_user) { create(:user, role: "Requester") }

  it "loads the edit page with the redesigned form" do
    sign_in admin

    get edit_user_path(target_user)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Edit User")
    expect(response.body).to include("User Identity")
    expect(response.body).to include("Access and Role")
    expect(response.body).to include("Save Changes")
  end

  it "shows each user's current assigned request count on the index page" do
    procurement_user = create(:user, role: "Procurement", email: "buyer@sheffield.ac.uk")
    create(:request, procurement_team_id: procurement_user.id, status: "Recieved")
    create(:request, procurement_team_id: procurement_user.id, status: "TriageStarted")
    create(:request, procurement_team_id: procurement_user.id, status: "Complete")
    sign_in admin

    get users_path

    document = Nokogiri::HTML(response.body)
    user_row = document.css("tbody tr").find { |row| row.text.include?("buyer@sheffield.ac.uk") }

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Assigned Requests")
    expect(user_row.text).to include("2")
  end
end
