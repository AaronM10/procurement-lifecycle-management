require "rails_helper"

RSpec.describe "Vendor pages", type: :request do
  let(:password) { "Password123!" }
  let(:admin) do
    create(:user,
      role: "Admin",
      email: "admin@sheffield.ac.uk",
      password: password,
      password_confirmation: password)
  end

  let!(:vendor) do
    Vendor.create!(
      name: "Example Supplier",
      category: "IT",
      description: "Provides software services",
      email: "supplier@example.com",
      phone_number: "0114 000 0000",
      address: "Sheffield"
    )
  end

  before do
    sign_in admin
  end

  it "loads the redesigned vendor directory" do
    get vendors_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Vendor Directory")
    expect(response.body).to include("All Vendors")
    expect(response.body).to include("Example Supplier")
  end

  it "loads the new vendor page" do
    get new_vendor_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("New Vendor")
    expect(response.body).to include("Vendor Details")
    expect(response.body).to include("Create Vendor")
  end

  it "loads an individual vendor page" do
    get vendor_path(vendor)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Example Supplier")
    expect(response.body).to include("Vendor Overview")
    expect(response.body).to include("Contact Details")
  end

  it "loads the edit vendor page" do
    get edit_vendor_path(vendor)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Edit Vendor")
    expect(response.body).to include("Vendor Details")
    expect(response.body).to include("Save Changes")
  end
end
