require "rails_helper"

RSpec.describe "Reports", type: :request do
  it "redirects guests to sign in" do
    get reports_path

    expect(response).to redirect_to(new_user_session_path)
  end

  it "allows admins to view the reports page" do
    sign_in create(:user, role: "Admin")

    get reports_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Reports")
    expect(response.body).to include("Report builder")
    expect(response.body).to include("Request Report")
  end

  it "allows procurement users to view the reports page" do
    sign_in create(:user, role: "Procurement")

    get reports_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Reports")
  end

  it "blocks requester users from the reports page" do
    sign_in create(:user, role: "Requester")

    get reports_path

    expect(response).to redirect_to(dashboard_path)
  end

  it "filters request report previews by status and keyword" do
    sign_in create(:user, role: "Admin")
    create(:request, title: "Laptop refresh", status: "Complete")
    create(:request, title: "Catering equipment", status: "Recieved")

    get reports_path, params: { source: "requests", query: "laptop", status: "Complete" }

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Laptop refresh")
    expect(response.body).not_to include("Catering equipment")
  end

  it "allows admins to report on users" do
    admin = create(:user, role: "Admin", email: "reports-admin@sheffield.ac.uk")
    sign_in admin

    get reports_path, params: { source: "users", role: "Admin" }

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("User Report")
    expect(response.body).to include("reports-admin@sheffield.ac.uk")
  end

  it "scopes procurement request reports to assigned requests" do
    procurement = create(:user, role: "Procurement")
    other_procurement = create(:user, role: "Procurement")
    sign_in procurement
    create(:request, title: "Assigned microscope", procurement_team_id: procurement.id)
    create(:request, title: "Other team laptop", procurement_team_id: other_procurement.id)

    get reports_path, params: { source: "requests" }

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Assigned microscope")
    expect(response.body).not_to include("Other team laptop")
  end

  it "does not expose the user report source to procurement users" do
    sign_in create(:user, role: "Procurement")

    get reports_path, params: { source: "users" }

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Request Report")
    expect(response.body).not_to include("User Report")
  end

  it "exports the filtered request report as CSV" do
    sign_in create(:user, role: "Admin")
    create(:request, title: "Laptop refresh", status: "Complete")
    create(:request, title: "Catering equipment", status: "Recieved")

    get reports_path(format: :csv), params: { source: "requests", query: "laptop", status: "Complete" }

    csv_lines = response.body.lines.map(&:chomp)
    expect(response).to have_http_status(:ok)
    expect(response.media_type).to eq("text/csv")
    expect(response.headers["Content-Disposition"]).to include("requests-report")
    expect(csv_lines.first).to include("Reference,Title,Department,Status")
    expect(csv_lines).to include(a_string_including("Laptop refresh"))
    expect(csv_lines).not_to include(a_string_including("Catering equipment"))
  end

  it "exports all matching CSV rows instead of only the preview limit" do
    sign_in create(:user, role: "Admin")
    26.times do |index|
      create(:request, title: "Bulk laptop #{index}", status: "Complete")
    end

    get reports_path(format: :csv), params: { source: "requests", query: "bulk laptop", status: "Complete" }

    csv_lines = response.body.lines
    expect(csv_lines.length).to eq(27)
  end
end
