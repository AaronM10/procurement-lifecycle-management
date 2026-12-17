Rails.application.routes.draw do
  devise_for :users, skip: [:registrations, :passwords, :cas_sessions, :cas_authenticatable],
                     controllers: { sessions: "users/sessions" }
  devise_scope :user do
    get "users/sso", to: "users/cas_sessions#new", as: :university_sso
    get "users/service", to: "users/cas_sessions#service", as: :user_cas_service
    get "users/unregistered", to: "devise/cas_sessions#unregistered", as: :unregistered_sso_user
    post "users/single_sign_out", to: "devise/cas_sessions#single_sign_out", as: :single_sign_out_user
  end

    # Defines the root path route ("/")
  root "pages#home"
  # Dashboard routes
  get :dashboard, to: "dashboard#index"
  get "dashboard/procurement", to: "dashboard#procurement", as: :procurement_dashboard
  get "dashboard/admin", to: "dashboard#admin", as: :admin_dashboard
  get :reports, to: "reports#index"

  # Risk Tiering routes
  get :risk_tiering, to: "risk_tiering#new"
  post :risk_tiering, to: "risk_tiering#create"

  # Resource routes
  resources :users
  resources :requests do
    post :search, on: :collection
    resource :triage # Nested triage under requests e.g. /requests/:request_id/triage
    resource :agreement
    resource :contract
  end
  resources :vendors
  resources :contracts, only: [:index]

  match '/403', to: 'errors#show', code: 403, via: :all
  match '/404', to: 'errors#show', code: 404, via: :all
  match '/422', to: 'errors#show', code: 422, via: :all
  match '/500', to: 'errors#show', code: 500, via: :all
  match '*unmatched_route', to: 'errors#show', code: 404, via: :all
end
