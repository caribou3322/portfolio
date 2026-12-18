require 'rails_helper'

RSpec.describe "Trips", type: :request do
  describe "GET /trips" do
    it "ログイン済みなら旅行一覧を表示できる" do
      user = User.create!(
        name: "テストユーザー",
        email: "trips_test@example.com",
        password: "password123"
      )

      sign_in user

      get trips_path

      expect(response).to have_http_status(:success)
    end
  end
end