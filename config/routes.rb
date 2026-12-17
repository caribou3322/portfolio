
Rails.application.routes.draw do
  # ユーザー認証
  devise_for :users

  # 旅行機能
  resources :trips, only: [:index, :new, :create, :edit, :update, :destroy]

  # トップページ
  root "trips#index"

  # ヘルスチェック
  get "up" => "rails/health#show", as: :rails_health_check

  # PWA
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
end
