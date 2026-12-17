class ContractsMailer < ApplicationMailer
  default from: 'Application Name <no-reply@sheffield.ac.uk>'
  def contract_review(request,url)  
    @request = request
    @url = url
    @procurement_email = request.procurement_member.email
    @request_id = request.id

    mail(to: @procurement_email, subject: 'Contract Review')
  end

  def contract_approved(request,url)
    @request = request
    @url = url
    @requeter_email = request.requester.email
    @request_title = request.title
    @request_key_info = request.key_information
    mail(to: @requeter_email, subject: "Contract Approved")
  end

end