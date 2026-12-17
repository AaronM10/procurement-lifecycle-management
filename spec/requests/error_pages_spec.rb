require 'rails_helper'

RSpec.describe 'Error pages', type: :request do
  describe 'front-end errors', :error_page do
    it 'shows the 404 error page for a missing route' do
      get '/this-page-does-not-exist'

      expect(response).to have_http_status(404)
      expect(response.body).to include('404')
      expect(response.body).to include('Page Not Found')
      expect(response.body).to include('The page you tried to open could not be found.')
      expect(response.body).to include('This usually means the link is broken')
    end

    it 'shows the 422 error page with a clear description' do
      get '/422'
      expect(response.body).to include('422 Unprocessable Entity')
      expect(response.body).to include('The change you wanted was rejected')
    end
  end

  describe 'back-end errors', :error_page do
    it 'shows the 500 error page for an unhandled exception' do
      allow_any_instance_of(PagesController).to receive(:home).and_raise(StandardError, 'Boom')
      get '500'
      expect(response).to have_http_status(:internal_server_error)
      expect(response.body).to include('Internal Server Error')
      expect(response.body).to include('Something went wrong')
    end
  end
end
