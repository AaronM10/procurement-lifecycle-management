class Users::SessionsController < Devise::SessionsController
  skip_before_action :authenticate_user!, raise: false
  skip_before_action :verify_signed_out_user, only: :destroy

  def create
    session.delete(:authenticated_via_sso)
    super
  end

  def destroy
    authenticated_via_sso = session[:authenticated_via_sso]
    signed_out = Devise.sign_out_all_scopes ? sign_out : sign_out(resource_name)
    session.delete(:authenticated_via_sso)
    remember_sso_logout if authenticated_via_sso
    set_flash_message! :notice, :signed_out if signed_out

    redirect_to after_session_sign_out_path(authenticated_via_sso),
                allow_other_host: authenticated_via_sso && deployed_environment?,
                status: Devise.responder.redirect_status
  end

  private

  def after_session_sign_out_path(authenticated_via_sso)
    return post_sso_logout_url if authenticated_via_sso

    after_sign_out_path_for(resource_name)
  end

  def post_sso_logout_url
    return new_user_session_url unless deployed_environment?

    new_user_session_url(**deployed_url_options)
  end

  def remember_sso_logout
    cookies.signed[:force_cas_renew] = {
      value: "1",
      httponly: true,
      same_site: :lax,
      secure: !Rails.env.development? && !Rails.env.test?
    }
  end

  def deployed_environment?
    Rails.env.demo? || Rails.env.production?
  end

  def deployed_url_options
    options = Rails.application.config.action_mailer.default_url_options.symbolize_keys.slice(:host, :protocol, :port)
    options[:protocol] ||= "https"
    options
  end
end
