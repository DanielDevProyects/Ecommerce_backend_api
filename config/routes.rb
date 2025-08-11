Rails.application.routes.draw do
  require 'sidekiq/web'
  
  post "/login" => "auth#login"

  resources :users
  resources :products
  resources :categories
  resources :purchases, only: [:create, :destroy]

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  # Defines the root path route ("/")
  # root "posts#index"

  # Letter opener routes for development
  if Rails.env.development?
    mount LetterOpenerWeb::Engine, at: "/letter_opener"
  end

  Rails.application.routes.draw do
    # ... tus otras rutas ...
    mount Sidekiq::Web => '/sidekiq'
  end
end
