Rails.application.routes.draw do
  mount Rswag::Ui::Engine => '/api-docs'
  mount Rswag::Api::Engine => '/api-docs' # Make sure this line is present
  require 'sidekiq/web'
  
  post "/login" => "auth#login"

  resources :users
  resources :products do
    collection do
      get 'most_purchased_by_category', to: 'products#get_most_purchased_products_by_category'
      get 'most_collected_by_category', to: 'products#get_most_collected_products_by_category'
    end
  end

  resources :categories
  resources :purchases do
    collection do
      get 'list_purchases_by_admin', to: 'purchases#get_list_purchases_by_admin'
      get 'list_purchases_count_by_granularity', to: 'purchases#get_list_purchases_count_by_granularity'
    end
  end
   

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
  mount Sidekiq::Web => '/sidekiq'
end
