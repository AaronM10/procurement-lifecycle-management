class RequestsMailer < ApplicationMailer
  default from: 'Application Name <no-reply@sheffield.ac.uk>'
  #Sends an email to each admin stating a new request has been made
  def new_request_email(request, base_url)
    @request = request
    @requester_name = user_name(@request.requester, fallback: "Unknown requester")
    @url = base_url + "/#{@request.id}"
    admin_emails = User.where(role: "Admin").pluck(:email)
    
    return if admin_emails.empty?
    mail(to: admin_emails, subject: 'New request added')
  end

  #Email informing a procurement team member has been assigned to a request
  def informing_procurement_email(procurement_member_email, request, base_url)
    @request_id = request.id
    @request = request
    @procurement_member_name = user_name(@request.procurement_member, fallback: "Procurement team member")
    @url = base_url + "/#{@request_id}"

    return if procurement_member_email.blank?
    mail(to: procurement_member_email,bcc: "", subject: 'Assignment of request')
  end
  
  #Email informing a requester the request has been updated
  def request_update_email(request_id, base_url)
    @request = Request.find(request_id)
    @requester_name = user_name(@request.requester, fallback: "Requester")
    @procurement_member_name = user_name(@request.procurement_member, fallback: "Unassigned")
    requester_email = @request.requester&.email
    @url = base_url + "/#{request_id}"

    return if requester_email.blank?
    mail(to: requester_email, subject: 'Request update')
  end

  private

  def user_name(user, fallback:)
    [user&.forename, user&.surname].compact.join(" ").presence || user&.email.presence || fallback
  end
end
