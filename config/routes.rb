Rails.application.routes.draw do
  get '/api-docs', to: 'api_docs#show', as: :api_docs
  get '/api-docs/v1/swagger.yaml', to: 'api_docs#openapi', as: :openapi_v1, format: false

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get 'up' => 'rails/health#show', as: :rails_health_check

  get 'service-worker' => 'rails/pwa#service_worker', as: :pwa_service_worker
  get '/offline' => 'welcome#offline', as: :pwa_offline

  draw :legacy
  draw :shortcuts

  direct :nostr_event do |nostr_event|
    "#{Setting.current.nostr_base_url}/#{nostr_event.event_identifier}"
  end

  direct :github_organization do
    "https://github.com/#{ENV.fetch('GITHUB_ORGANIZATION', nil)}"
  end

  direct :github_repository do
    organization = ENV.fetch('GITHUB_ORGANIZATION', nil)
    repository = ENV.fetch('GITHUB_REPOSITORY', nil)

    "https://github.com/#{organization}/#{repository}"
  end

  namespace :maps do
    resource :referer, only: :update
  end

  localized do
    root 'welcome#index'

    get '/manifest' => 'rails/pwa#manifest', as: :pwa_manifest

    resource :session, only: %i[new create destroy]
    get '/:locale/session', to: redirect('/%{locale}/session/new')
    get '/session', to: redirect('/session/new')

    resource :collective, only: :show
    resource :ecosystem, only: :show
    resources :coins, only: :show
    resources :countries, only: %i[index show], constraints: { id: /[a-z]{2}/ }
    resources :local_groups, only: %i[index]

    resources :questions, only: [] do
      collection do
        get :results
        post :fetch_levels
        post :fetch_services
      end
    end

    get '/map/embed', to: 'maps/embeds#show', as: :maps_embed

    constraints zoom: /\d+/,
                lat: /[+-]?(\d*\.)?\d+/,
                lon: /[+-]?(\d*\.)?\d+/ do
      get '/map', to: 'maps#index', as: :maps
      get '/map/:zoom', to: 'maps#index'
      get '/map/:zoom/:lat', to: 'maps#index'
      get '/map/:zoom/:lat/:lon', to: 'maps#index', as: :pretty_map
    end

    get '/map/fetch_markers', to: 'maps#fetch_markers'
    get '/map/merchants(.:format)', to: 'maps#export_merchants', as: :export_merchants

    concern :reportable do
      resource :report, only: %i[new create], module: :articles
    end

    resources :projects, only: %i[index show], concerns: :reportable

    resources :merchant_proposals, only: %i[index new create]

    concern :commentable do
      resources :comments, only: %i[index new create] do
        scope module: :comments do
          resource :report, only: %i[new create]
        end
      end
    end

    resources :merchants, only: %i[index show], concerns: :commentable do
      scope module: :merchants do
        resource :popup, only: :show
        resource :itinerary, only: %i[new create]
        resource :report, only: %i[new create]
      end
    end

    resources :directories, path: 'directory', only: %i[index new create show], concerns: :commentable
    resources :coin_wallets, only: :show
    resources :delivery_zones, only: [] do
      collection do
        get :mode_values
      end
    end

    resource :faq, only: %i[show]
    resource :journey, only: %i[show]
    resources :risks, only: %i[index]
    resources :media, only: %i[index]
    resources :contacts, only: %i[show]

    resources :blogs, only: %i[index show], concerns: :reportable
    resources :tutorials, only: %i[index show], concerns: :reportable

    resource :search, only: :show do
      get :filters
      get :map
    end

    resource :statistics, only: :show, path: 'stats' do
      get :daily_merchants
    end

    resource :glossaries, path: 'glossary', only: :show do
      resources :terms, only: :show, module: :glossaries
    end
    resources :announcements, only: :index

    namespace :admin do
      root 'dashboards#show'
      resource :dashboard, only: %i[show]

      mount MissionControl::Jobs::Engine, at: '/jobs'
      mount ActiveAnalytics::Engine, at: '/analytics'

      resources :users, except: :show do
        post :impersonate, on: :member
        post :stop_impersonating, on: :collection
      end

      resource :profile, only: %i[edit update]
      resource :setting, only: %i[edit update]

      resources :merchants, only: %i[index show edit update destroy] do
        get :export, on: :collection

        scope module: :merchants do
          resource :reactivate, only: :create

          member do
            resource :directory_converters, only: :create
          end

          collection do
            resource :assign_countries, only: %i[create], as: :merchants_assign_countries
            resource :batch_actions, only: %i[update destroy], as: :merchants_batch_actions
            resource :refresh, only: %i[create], as: :merchants_refresh
          end
        end
      end

      resources :merchant_syncs, only: %i[index show edit update destroy] do
        scope module: :merchant_syncs do
          resource :failed_steps_rerun, only: :create
        end
      end

      resources :merchant_sync_steps, only: [] do
        scope module: :merchant_sync_steps do
          resource :rerun, only: :create
        end
      end

      resources :nostr_events, only: %i[index show]
      resources :comments, only: %i[index update destroy]
      resources :directories, path: 'directory', except: :show do
        get :export, on: :collection

        member do
          patch :update_position
        end
      end

      resources :announcements
      resources :ecosystem_items, except: :show
      resources :api_tokens
    end

    namespace :api do
      namespace :v1, defaults: { format: :json } do
        resources :merchants, only: %i[index show]
        resources :directories, path: 'directory', only: %i[index show]
        resource :statistics, only: :show
      end
    end
  end

  namespace :admin do
    resources :users, only: [] do
      resource :test_email, only: :create, module: :users
    end
  end

  namespace :addresses do
    resource :search, only: :show
  end

  namespace :statistics do
    post :toggle_atms
  end

  resource :license, only: :show

  # Catch requests using an unsupported locale prefix (e.g. /xx/some-page).
  # This keeps localized URLs consistent by redirecting users to the same path
  # with the best supported locale (browser preference, session, or default locale).
  constraints locale: /[a-zA-Z]{2}/ do
    match '/:locale/*path',
          to: 'public#redirect_to_localized_path',
          via: :all
  end

  mount LetterOpenerWeb::Engine, at: '/letter_opener' if Rails.env.development?
end
