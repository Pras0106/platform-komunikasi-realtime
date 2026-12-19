Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      get "health", to: "health#index"

      post "auth/login", to: "auth#login"
      post "auth/demo", to: "auth#demo"
      get "auth/me", to: "auth#me"

      get "workspace", to: "workspaces#show"

      resources :projects, only: %i[index show create update destroy] do
        resources :tasks, only: %i[index create]
      end

      resources :tasks, only: %i[index show create update destroy]

      get "billing", to: "billing#show"
      patch "billing/subscription", to: "billing#update_subscription"
    end
  end
end
