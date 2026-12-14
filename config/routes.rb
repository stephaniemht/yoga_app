Rails.application.routes.draw do
  get "presentations/update"
  get "presentations/edit"
  devise_for :users
  get "admin/dashboard"
  get "/politique-de-confidentialite", to: "pages#privacy_policy", as: :privacy_policy
  get "/mentions-legales", to: "pages#legal_mentions", as: :legal_mentions
  get "/randonnee", to: "pages#randonnee", as: :randonnee
  get "/sejours-yoga-randonnee", to: "pages#sejours", as: :sejours_yoga_randonnee
  get "/evjf-entreprises-yoga-randonnee", to: "pages#evjf", as: :evjf_entreprises
  get "/cours-particuliers-yoga", to: "pages#cours_particuliers", as: :cours_particuliers
  get "/yoga-pra-loup", to: "pages#pra_loup", as: :yoga_pra_loup
  get "/pratiques-de-yoga", to: "pages#pratiques", as: :pratiques_yoga
  get "/sitemap.xml", to: "sitemaps#show", as: :sitemap, format: false, defaults: { format: "xml" }
  get "/sitemap.xml.gz", to: redirect("/sitemap.xml"), format: false

  resources :courses
  resources :hikes
  resources :contacts, only: [:new, :create]
  resources :presentations, only: [:edit, :update]
  resource :about_section, only: [:edit, :update]
  resource :hikes_intro, only: [:edit, :update]
  resource :page_texts, only: [:edit, :update]


  namespace :admin do
    get 'dashboard', to: 'admin#dashboard'
  end

  root to: "pages#home"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  # Defines the root path route ("/")
  # root "posts#index"
end
