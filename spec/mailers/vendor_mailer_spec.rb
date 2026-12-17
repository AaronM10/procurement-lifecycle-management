require "rails_helper"

RSpec.describe VendorMailer, type: :mailer do
   
  describe "new vendor notification" do

    let!(:user) {FactoryBot.create(:user, email: "someone@sheffield.ac.uk", role: "requester")}
    let!(:admin) {FactoryBot.create(:user, email: "admin@sheffield.ac.uk", role: "admin")}
    let!(:vendor) {FactoryBot.create(:vendor, name: "Test Vendor")}
    let!(:mail) { VendorMailer.new_vendor_email(vendor, "") }

    it "renders the headers" do
      expect(mail.subject).to eq("New Vendor has been added")
      expect(mail.to).to eq([admin.email])
      expect(mail.from).to eq(["no-reply@sheffield.ac.uk"])
    end

    it "renders the body" do
      expect(mail.body.encoded).to match("Test Vendor")
    end
  end
end
