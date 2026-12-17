class VendorMailer < ApplicationMailer
  default from: 'Application Name <no-reply@sheffield.ac.uk>'
  #Email informing admins of a new vendor
  def new_vendor_email(vendor, url)
    @vendor = vendor
    @url = url
    admin_emails = User.where(role: "Admin").pluck(:email)
    mail(to: admin_emails, subject: 'New Vendor has been added')
  end
end
