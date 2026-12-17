require "rails_helper"

#Different type of test with :mailer, which only sends the email instead given necessary inputs
RSpec.describe ContractsMailer, type: :mailer do
  describe "contract_approved" do

    let!(:user) {FactoryBot.create(:user, email: "amojica1@sheffield.ac.uk",role: "Requester")}
    let!(:user2) {FactoryBot.create(:user, email: "cmojica1@sheffield.ac.uk",role: "Procurement")}
    let!(:vendor) {FactoryBot.create(:vendor, name: "Test Vendor")}
    let!(:request) {FactoryBot.create(:request,
      requester_id: user.id,
      procurement_team_id: user2.id,
      date_submitted: 3.months.ago,
      status: "AwaitingVendor")}
    let!(:contract) {FactoryBot.create(:contract, request_id: request.id, vendor_id: vendor.id)}
    let!(:mail) { ContractsMailer.contract_approved(request,"") }

    it "renders the headers" do
      
      #Testing that it sends the email with the correct subject, to and from address      
      expect(mail.subject).to eq("Contract Approved")
      expect(mail.to).to eq([user.email])
      expect(mail.from).to eq(["no-reply@sheffield.ac.uk"])

    end

    it "renders the body" do
      #Testing that the email body contains the contract title
      expect(mail.body.encoded).to match("Contract Approved!")
    end
  end

  describe "contract_review" do
    let!(:user) {FactoryBot.create(:user, email: "user11@sheffield.ac.uk",role: "Requester")}
    let!(:user2) {FactoryBot.create(:user, email: "user12@sheffield.ac.uk",role: "Procurement")}
    let!(:request) {FactoryBot.create(:request,
      requester_id: user.id,
      procurement_team_id: user2.id,
      date_submitted: 3.months.ago,
      status: "Complete",)}
    let!(:vendor) {FactoryBot.create(:vendor, name: "Test Vendor")}
    let!(:contract) {FactoryBot.create(:contract, request_id: request.id, vendor_id: vendor.id)}
    let!(:mail) { ContractsMailer.contract_review(request,"") }
    it "renders the headers" do
      expect(mail.subject).to eq("Contract Review")
      expect(mail.to).to eq([user2.email])
      expect(mail.from).to eq(["no-reply@sheffield.ac.uk"])
    end

    it "renders the body" do
      expect(mail.body.encoded).to match("You have a request to review.")
    end
  end

end
