Rails.application.routes.draw do
  devise_for :users, controllers: {
    omniauth_callbacks: "users/omniauth_callbacks"
  }
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  if Rails.env.development?
    mount LetterOpenerWeb::Engine, at: "/letter_opener"
  end
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # Defines the root path route ("/")
  # root "posts#index"
  root "start_pages#top"
  get "privacy", to: "start_pages#privacy"
  get "terms", to: "start_pages#terms"
  resources :incidents do
    resources :books, only: :create do
      collection do
        get :search
        get :autocomplete
      end
    end
    resources :incident_times, only: %i[ index new create edit update destroy ] do
      member do
        patch :move_higher
        patch :move_lower
      end
    end
    resources :characters, only: %I[ index new create edit update destroy]
    resources :memos, only: %I[ index new create edit update destroy]
    resources :character_relationships, only: %i[index new create edit update destroy]
  end
end
