# Preview all emails at http://localhost:3000/rails/mailers/contracts_mailer_mailer
class ContractsMailerPreview < ActionMailer::Preview

  # Preview this email at http://localhost:3000/rails/mailers/contracts_mailer_mailer/contract_review
  def contract_review
    ContractsMailer.contract_review
  end

  # Preview this email at http://localhost:3000/rails/mailers/contracts_mailer_mailer/contract_approved
  def contract_approved
    ContractsMailer.contract_approved
  end

  # Preview this email at http://localhost:3000/rails/mailers/contracts_mailer_mailer/contract_rejected
  def contract_rejected
    ContractsMailer.contract_rejected
  end

end
