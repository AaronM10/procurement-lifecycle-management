class ErrorsController < ActionController::Base
  layout false

  ERROR_DETAILS = {
    403 => {
      title: '403 Forbidden Error',
      description: 'You are not allowed to access this page',
      explanation: 'This page is not allowed to be viewed by you'
    },
    404 => {
      title: '404 Page Not Found',
      description: 'The page you tried to open could not be found.',
      explanation: 'This usually means the link is broken, the page has moved, or the address was typed incorrectly.'
    },
    422 => {
      title: '422 Unprocessable Request',
      description: 'The request could not be completed.',
      explanation: 'The information sent by the browser could not be processed. Try going back and submitting the page again.'
    },
    500 => {
      title: '500 Internal Server Error',
      description: 'Something went wrong while loading this page.',
      explanation: 'This is a server-side problem. Please try again in a moment. If it keeps happening, contact support.'
    }
  }.freeze

  def show
    @status_code = requested_status_code
    @error_details = ERROR_DETAILS.fetch(@status_code)

    render status: @status_code
  end

  private
    def requested_status_code
      code = params[:code].presence || request.path.delete_prefix('/')
      normalized_code = code.to_i

      ERROR_DETAILS.key?(normalized_code) ? normalized_code : 500
    end
end
