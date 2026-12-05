Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token

  namespace :admin do
    root "dashboard#show"
    resource :settings, only: %i[edit update], controller: "settings"

    resources :posts do
      member do
        patch :publish
        patch :unpublish
      end
    end

    resources :pages do
      member do
        patch :publish
        patch :unpublish
      end

      resources :sections, controller: "page_sections" do
        member do
          patch :move_up
          patch :move_down
        end
      end
    end

    resources :categories
    resources :tags
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Public site
  root "pages#home"
  resources :posts, only: %i[index show], param: :slug
  resources :categories, only: :show, param: :slug
  resources :tags, only: :show, param: :slug
  get "pages/:slug", to: "pages#show", as: :page
end
