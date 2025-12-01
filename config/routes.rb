Rails.application.routes.draw do
  devise_for :users, controllers: {
    registrations: 'users/registrations'
  }
  root "home#index"

  # User routes
  get 'dashboard', to: 'users#dashboard', as: :user_dashboard
  get 'profile', to: 'users#profile', as: :user_profile

  # Admin routes
  namespace :admin do
    root 'dashboard#index'
    get 'dashboard', to: 'dashboard#index'
    
    resources :users do
      member do
        get 'courses' # For viewing a user's courses
      end
    end
    
    # Admin enrollment management
    post 'enroll_user', to: 'users#enroll_user'
    delete 'unenroll_user', to: 'users#unenroll_user'
    
    resources :enrollments # Allow all standard RESTful actions
  end
  
  resources :courses do
    member do
      post :enroll
      delete :unenroll
    end
    
    resources :chapters do
      member do
        patch :move
      end
      resources :lessons do
        member do
          post :complete
        end
      end
      resources :quizzes do
        resources :quiz_questions, as: :questions, path: 'questions'
      end
      resources :quiz_attempts, as: :attempts, path: 'attempts' do
        member do
          patch :submit
        end
      end
    end
    resources :enrollments, only: [:create, :destroy]
  end

  resources :enrollments, only: [:index, :show]
  
  # Markdown uploads for images
  post '/markdown_uploads', to: 'markdown_uploads#create'

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
