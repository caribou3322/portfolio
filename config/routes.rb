
Rails.application.routes.draw do
  post "guest_login",
     to: "guest_sessions#create",
     as: :guest_login
  get "settlements/show"
  # ユーザー認証
  devise_for :users

  # 旅行機能
  resources :trips, only: [:index, :new, :create, :edit, :update, :destroy] do
    member do
      get :invite
    end

    resources :expenses, only: [:index, :new, :create, :edit, :update, :destroy]

    resources :activity_logs, only: [:index]

    resource :settlement, only: [:show]
  end

  # ゲスト参加機能
  get "join/:invite_token", to: "trip_members#new", as: :join_trip
  post "join/:invite_token", to: "trip_members#create"

  # ゲスト専用画面
  get "guest/trips/:id", to: "trip_members#show", as: :guest_trip

  # トップページ
  root "trips#index"

  # ヘルスチェック
  get "up" => "rails/health#show", as: :rails_health_check

  # PWA
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
end
