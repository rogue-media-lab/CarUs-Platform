Rails.application.routes.draw do
  mount ActionCable.server => "/cable"

  # =====================================================================
  # CarUs — Two-sided auto shop + car owner platform
  # =====================================================================
  scope "/carus", module: nil do
    devise_for :car_owners, controllers: {
      registrations: "car_us/registrations"
    }
    devise_for :technicians, skip: [ :registrations ], controllers: { sessions: "technicians/sessions" }  # shop-provisioned

    # Public landing page — shop directory
    root to: "car_us/pages#home", as: :carus_root

    # Post-registration welcome
    get "welcome", to: "car_us/pages#welcome", as: :carus_welcome

    # Onboarding flow — processing + AI chat
    get "onboarding/processing", to: "car_us/onboarding#processing", as: :onboarding_processing
    get "onboarding/chat", to: "car_us/onboarding#chat", as: :onboarding_chat
    post "onboarding/chat", to: "car_us/onboarding#message"
    get "onboarding/waiting", to: "car_us/onboarding#waiting", as: :onboarding_waiting

    # Individual shop landing pages
    resources :shops, only: [ :show ], param: :slug, controller: "car_us/shops", as: :carus_shops

    # Customer routes (authenticated car owners)
    authenticate :car_owner do
      resource :profile, only: [ :show, :edit, :update ], controller: "car_us/profiles"
      resources :notifications, only: [ :index ], controller: "car_us/notifications"
      resources :vehicles, only: [ :index, :show, :new, :create, :edit, :update ], controller: "car_us/vehicles" do
        resource :manual, only: [ :show ], controller: "car_us/manuals"
        resource :chat, only: [ :create ], controller: "car_us/vehicle_chat"
        resources :service_records, only: [ :index ], controller: "car_us/service_records"
        resources :booking_requests, only: [ :new, :create ], controller: "car_us/booking_requests" do
          collection do
            post :confirm
            get :thank_you
          end
        end
        resources :concerns, only: [ :new, :create ], controller: "car_us/concerns"
      end
      resources :coupons, only: [ :index, :show ], controller: "car_us/coupons"
      resources :services, only: [ :index ], controller: "car_us/services"
      get "rewards", to: "car_us/rewards#index"
    end

    # Manager Portal (authenticated technicians)
    namespace :manager, module: "car_us/manager" do
      root to: "dashboard#index"
      resources :flash_alerts, only: [ :index, :new, :create, :show, :edit, :update, :destroy ]
      resources :customers, only: [ :index ] do
        collection do
          get :search
        end
      end
      resources :services, only: [ :index, :new, :create, :edit, :update, :destroy ]
      resources :technicians, only: [ :index, :new, :create, :edit, :update, :destroy ]
      resources :bookings, only: [ :edit, :update ], controller: "bookings"
      resource :settings, only: [ :edit, :update ], controller: "settings"
      resources :cross_references, only: [ :index, :create ], controller: "cross_references" do
        collection do
          get :report
          post :create_from_report
        end
      end
      get "reports/shop", to: "reports#shop_weekly", as: :shop_report
      get "reports/leaderboard", to: "reports#leaderboard", as: :tech_leaderboard
    end

    # Tech mobile tools (authenticated technicians, Paper design)
    authenticate :technician do
      resources :conversations, only: [ :index, :show, :create, :destroy ], controller: "car_us/conversations" do
        member do
          post :create_message
          get :poll
          post :complete_job
        end
      end
      resource :tech_profile, only: [ :show, :edit, :update ], controller: "car_us/tech_profiles" do
        get :weekly_report, on: :member
      end
      resources :tech_lookups, only: [ :index, :show, :new, :create ], controller: "car_us/tech_lookups" do
        member do
          patch :update_specs
        end
        resources :service_jobs, only: [ :create, :edit, :update, :show, :destroy ], controller: "car_us/service_jobs" do
          member do
            post :complete
          end
        end
      end
      get "customer_lookups", to: "car_us/tech_lookups#customer_lookup", as: :customer_lookups
    end
  end

  # =====================================================================
  # Waypoint — shop-floor tech assistant (demo; agent lives on Thinkpad)
  # =====================================================================
  get "waypoint", to: "waypoint#index", as: :waypoint
  get "waypoint/demo", to: "waypoint#demo", as: :waypoint_demo
  get "waypoint/app", to: "waypoint#app", as: :waypoint_app
  get "waypoint/estimate", to: "waypoint#estimate", as: :waypoint_estimate
  post "waypoint/capture", to: "waypoint#capture", as: :waypoint_capture
  post "waypoint/log", to: "waypoint#log", as: :waypoint_log
  patch "waypoint/jobs/:id", to: "waypoint#update", as: :waypoint_job_update
  get "waypoint/welcome", to: "waypoint#welcome", as: :waypoint_welcome
  get "waypoint/labs-lounge", to: "waypoint#labs_lounge", as: :waypoint_labs_lounge
  get "waypoint/threads/brakes", to: "waypoint#brakes", as: :waypoint_brakes
  get "waypoint/threads/radiator", to: "waypoint#radiator", as: :waypoint_radiator

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # App root goes to the CarUs platform landing page
  root "car_us/pages#home"
end
