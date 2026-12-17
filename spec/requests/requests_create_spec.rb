require "rails_helper"

RSpec.describe "Creating requests", type: :request do
  let(:requester) { create(:user, email: "requester.create@sheffield.ac.uk", role: "Requester") }
  let!(:admin) { create(:user, email: "admin.create@sheffield.ac.uk", role: "Admin") }

  let(:valid_request_params) do
    {
      budget_approved: true,
      budget_value: 1000,
      cost_code: "CC123",
      date_required_by: 30.days.from_now.to_date,
      department_name: "CIC IT Services",
      title: "New demo request",
      estimated_procurement_value: 500,
      is_renewal: false,
      key_information: "Some key info",
      known_providers: "Provider A",
      previous_tier: 1,
      requirement_type: "Goods",
      social_value_and_sustainability: "Some sustainability info",
      requester_id: admin.id
    }
  end

  it "uses the signed in user as the requester and ignores submitted requester ids" do
    sign_in requester

    post requests_path, params: { request: valid_request_params }

    expect(response).to redirect_to(requests_path)
    created_request = Request.order(:id).last
    expect(created_request.requester).to eq(requester)
    expect(ActionMailer::Base.deliveries.last.body.encoded).to include("Test User")
  end
end
