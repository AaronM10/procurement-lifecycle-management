class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception, prepend: true
  before_action :authenticate_user!
  rescue_from CanCan::AccessDenied, with: :user_not_authorized
  before_action :update_headers_to_disable_caching

  private
    def update_headers_to_disable_caching
      response.headers['Cache-Control'] = 'no-cache, no-store, private, must-revalidate'
      response.headers['Pragma'] = 'no-cache'
      response.headers['Expires'] = '-1'
    end

    def after_sign_out_path_for(_resource_or_scope)
      new_user_session_path
    end

    def after_sign_in_path_for(resource)
      return admin_dashboard_path if resource.role_admin?
      return procurement_dashboard_path if resource.role_procurement?
      return requests_path if resource.role_requester?

      requests_path
    end

    def user_not_authorized
      redirect_to dashboard_path, alert: "You are not authorized to access that page."
    end
end
