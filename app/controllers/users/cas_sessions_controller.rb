class Users::CasSessionsController < Devise::CasSessionsController
  def new
    RackCAS.config.service = cas_service_url

    redirect_to cas_login_url(force_renew: consume_force_cas_renew?), allow_other_host: true
  end

  def service
    resource = warden.authenticate!(scope: resource_name)
    session[:authenticated_via_sso] = true

    redirect_to after_sign_in_path_for(resource), allow_other_host: true
  end

  private

  def cas_login_url(force_renew:)
    login_params = force_renew ? { renew: true } : {}
    RackCAS::Server.new(RackCAS.config.server_url).login_url(cas_service_url, login_params).to_s
  end

  def consume_force_cas_renew?
    force_renew = cookies.signed[:force_cas_renew].present?
    cookies.delete(:force_cas_renew)
    force_renew
  end
end
