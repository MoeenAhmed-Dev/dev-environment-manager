Rails.application.routes.draw do
  devise_for :users
  root 'dashboard#index'

  resources :projects do
    member do
      patch :start
      patch :stop
      patch :restart
    end
    
    resources :containers, only: [:show, :destroy] do
      member do
        patch :start
        patch :stop
        patch :restart
        get :logs
      end
    end
    
    resources :databases, only: [:show, :destroy] do
      member do
        patch :test_connection
        patch :backup
      end
    end
    
    resources :environment_variables, only: [:create, :update, :destroy]
  end

  # API endpoints for AJAX calls
  namespace :api do
    namespace :v1 do
      resources :projects, only: [:index, :show] do
        resources :containers, only: [:show]
        resources :system_stats, only: [:index]
      end
    end
  end

  # ActionCable mount
  mount ActionCable.server => '/cable'

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
