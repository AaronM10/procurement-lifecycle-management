require "rails_helper"

RSpec.describe RequestsMailer, type: :mailer do
  describe "new_request_email" do

    let!(:user) {FactoryBot.create(:user, email: "amojica1@sheffield.ac.uk",role: "Requester")}
    let!(:user2) {FactoryBot.create(:user, email: "cmojica1@sheffield.ac.uk",role: "Procurement")}
    let!(:user3) {FactoryBot.create(:user, email: "admin@sheffield.ac.uk",role: "Admin")}
    let!(:vendor) {FactoryBot.create(:vendor, name: "Test Vendor")}
    let!(:request) {FactoryBot.create(:request,
      requester_id: user.id,
      date_submitted: 3.months.ago,
      status: "Recieved")}

    let!(:mail) { RequestsMailer.new_request_email(request, "") }
    
    it "renders the headers" do
      
      #Testing that it sends the email with the correct subject, to and from address      
      expect(mail.subject).to eq("New request added")
      expect(mail.to).to eq(["admin@sheffield.ac.uk"])
      expect(mail.from).to eq(["no-reply@sheffield.ac.uk"])

    end

    it "renders the body" do
      #Testing that the email body contains the contract title
      expect(mail.body.encoded).to match("New Request Submitted")
    end
  end

  describe "informing_procurement" do

    let!(:user) {FactoryBot.create(:user, email: "amojica1@sheffield.ac.uk",role: "Requester")}
    let!(:user2) {FactoryBot.create(:user, email: "cmojica1@sheffield.ac.uk",role: "Procurement")}
    let!(:vendor) {FactoryBot.create(:vendor, name: "Test Vendor")}
    let!(:request) {FactoryBot.create(:request,
      requester_id: user.id,
      procurement_team_id: user2.id,
      date_submitted: 3.months.ago,
      status: "TriageStarted")}

    let!(:mail) { RequestsMailer.informing_procurement_email(user2.email, request, "") }
    
    it "renders the headers" do
      
      #Testing that it sends the email with the correct subject, to and from address      
      expect(mail.subject).to eq("Assignment of request")
      expect(mail.to).to eq([user2.email])
      expect(mail.from).to eq(["no-reply@sheffield.ac.uk"])

    end

    it "renders the body" do
      #Testing that the email body contains the contract title
      expect(mail.body.encoded).to match("Request Assignment")
    end
  end

   describe "request_update" do

    let!(:user) {FactoryBot.create(:user, email: "amojica1@sheffield.ac.uk",role: "Requester")}
    let!(:user2) {FactoryBot.create(:user, email: "cmojica1@sheffield.ac.uk",role: "Procurement")}
    let!(:vendor) {FactoryBot.create(:vendor, name: "Test Vendor")}
    let!(:request) {FactoryBot.create(:request,
      requester_id: user.id,
      procurement_team_id: user2.id,
      date_submitted: 3.months.ago,
      status: "TriageStarted")}

    let!(:mail) { RequestsMailer.request_update_email(request.id, "") }
    
    it "renders the headers" do
      
      #Testing that it sends the email with the correct subject, to and from address      
      expect(mail.subject).to eq("Request update")
      expect(mail.to).to eq([user.email])
      expect(mail.from).to eq(["no-reply@sheffield.ac.uk"])

    end

    it "renders the body" do
      #Testing that the email body contains the contract title
      expect(mail.body.encoded).to match("Request Updated")
    end
  end
end
