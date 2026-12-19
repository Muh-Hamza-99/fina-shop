Rails.application.routes.draw do
  # Provider webhooks answer on any host.
  get "webhooks/whatsapp", to: "webhooks/whatsapp#verify"
  post "webhooks/whatsapp", to: "webhooks/whatsapp#create"
  post "webhooks/payments/:provider", to: "webhooks/payments#create", as: :payments_webhook
  post "webhooks/pos", to: "webhooks/pos#create", as: :pos_webhook
  post "webhooks/stripe", to: "webhooks/stripe#create", as: :stripe_webhook

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # fina.shop: marketing and signup
  constraints Hosts::Apex do
    root "home#index"
  end

  # app.fina.shop: merchant admin
  constraints Hosts::Admin do
    scope module: :admin, as: :admin do
      root "dashboards#show"

      resources :products, except: :show do
        post :price_preview, on: :collection, to: "product_price_previews#create"
        post :suggestion, on: :collection, to: "product_suggestions#create"
      end
      resources :categories, except: :show
      resource :inventory, only: %i[show update]
      resources :catalog_imports, only: %i[new create show] do
        post :publish, on: :member
      end
      resources :catalog_import_rows, only: %i[edit update]
      resources :quote_requests, only: %i[index show] do
        resource :quote, only: :create
      end
      resources :customers, only: %i[index update]
      resource :analytics, only: :show
      resource :theme, only: %i[show update]
      resource :store_settings, only: %i[show update]
      resource :pos_sync, only: %i[show update] do
        post :stock_count, on: :member
        post :retry_dead, on: :member
      end
      resources :orders, only: [] do
        post :fulfill, to: "order_actions#fulfill"
        post :cancel, to: "order_actions#cancel"
        post :confirm_payment, to: "order_actions#confirm_payment"
      end
      resource :domain_check, only: :show
      resource :onboarding, only: %i[show update]
      resource :billing, only: :show do
        post :subscribe, on: :member
        post :portal, on: :member
      end
      resource :whatsapp_simulator, path: "demo/whatsapp", only: :show do
        post :reply
      end

      get "demo/sign_in", to: "demo_sessions#show", as: :demo_sign_in
      get "signup", to: "signups#new"
      post "signup", to: "signups#create"
      resource :session, only: %i[new create destroy]
      resources :passwords, param: :token, only: %i[new create edit update]
    end
  end

  # <slug>.fina.shop or a custom domain: buyer storefront
  constraints Hosts::Storefront do
    scope module: :storefront, as: :storefront do
      root "homes#show"
      resources :categories, only: :show
      resources :products, only: :show
      resource :cart, only: :show
      resources :cart_items, path: "cart/items", only: %i[create update destroy]
      get "quick-order", to: "quick_orders#show", as: :quick_order
      resource :session, only: %i[new create destroy], controller: "customer_sessions"
      resource :session_code, path: "session/code", only: %i[new create], controller: "customer_session_codes"
      resource :account, only: %i[show update]
      resources :quote_requests, path: "requests", only: %i[index show create] do
        post :reorder, on: :member
      end
      resources :quotes, param: :token, only: :show do
        member do
          post :accept
          post :reject
          post :revise
        end
        resource :checkout, only: %i[show create]
        resource :receipt, only: :show
      end
      resources :demo_payments, path: "pay/demo", param: :external_id, only: %i[show update]
      get "pay/return/:key", to: "payment_returns#show", as: :payment_return
      resources :offline_payments, path: "pay/offline", param: :key, only: %i[show update]
      get ".well-known/apple-developer-merchantid-domain-association", to: "apple_pay_domains#show"
    end
  end
end
