class UserMailer < ApplicationMailer
  default from: 'Application Name <no-reply@sheffield.ac.uk>'
  #The file name for html is new_request_email.html.haml

  #Email about checking on a renenwed contract
  def contract_checkup_email(request, url)

    @request = request
    @procurement_member = @request.procurement_member.email
    @url = url
    mail(to: ENV.fetch('CONTRACT_ALERT_EMAIL', 'procurement@example.com'),bcc: "", subject: 'Contract Checkup')
    mail(to: @procurement_member ,bcc: "", subject: 'Contract Checkup')
  end  

  #Email informing when a contract has been made
  def contract_made_email(request, url)

    @request = request
    @requester_email = request.requester.email
    @url = url
    mail(to: ENV.fetch('CONTRACT_ALERT_EMAIL', 'procurement@example.com'),bcc: "", subject: 'Contract has been made')
    mail(to: @requester_email,bcc: "", subject: 'Contract has been made. ')
  end
end
