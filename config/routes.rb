Rails.application.routes.draw do
  mount MissionControl::Jobs::Engine => "/jobs"
  get 'locations/provinces', to: 'locations#provinces'

  if Rails.env.development?
    mount LetterOpenerWeb::Engine, at: "/letter_opener"
  end

  scope "(:locale)", locale: /#{I18n.available_locales.join("|")}/ do
    namespace :admin do
      resources :processed_dates, only: %i[destroy]
      resources :accounts, shallow: true do
        member do
          put :activate
          put :unactivate
          put :unarchived
        end
        resources :users
        resources :organizations, except: %i[new create]
      end
      resources :organizations do
        resources :environments
        resources :workspaces, only: [ :index ]
      end
      resources :users
      root "dashboard#index"
    end

    namespace :member do
      get 'errors/e403', to: 'errors#e403_member'
      resources :accounts
      resources :organizations do
        collection do
          get 'search'
        end
      end
      resources :projects do
        collection do
          get 'search'
        end
      end
      resources :workspaces do
        collection do
          get 'search'
        end
      end
      resources :state_stores do
        collection do
          get 'search'
        end
      end
      resources :state_store_items do
        member do
          patch :pin
          patch :copy
          delete :remove
        end
      end
      resources :tree_views, only: [ :index ]
      resources :token_workspaces
      resource :wizard, only: [] do
        get :organization
        post :organization, action: :save_organization

        get :project
        post :project, action: :save_project

        get :workspace
        post :workspace, action: :save_workspace
      end
      root "dashboard#index"
    end

    resource :session
    resources :passwords, param: :token
    resource :registration, only: %i[new create]
    resources :email_verifications, only: %i[create edit], param: :token
    resources :users, only: %i[edit update show]
    root "member/dashboard#index"
  end
  get "up" => "rails/health#show", as: :rails_health_check
  get 'errors/feature403', to: 'errors#feature403'
  get 'errors/e403', to: 'errors#e403'
  get 'errors/e403_invite', to: 'errors#e403_invite'
  get '/auth/:provider/callback', to: 'sessions#omniauth'
  get '/auth/failure', to: redirect('/')
end
