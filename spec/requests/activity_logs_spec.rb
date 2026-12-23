
require 'rails_helper'

RSpec.describe "ActivityLogs", type: :request do
  describe "GET /trips/:trip_id/activity_logs" do
    it "ログイン済みのオーナーなら操作履歴を表示できる" do
      user = User.create!(
        name: "テストユーザー",
        email: "activity_logs_test@example.com",
        password: "password123"
      )

      trip = Trip.create!(
        owner: user,
        title: "テスト旅行",
        start_date: Date.current,
        end_date: Date.current + 2.days
      )

      sign_in user

      get trip_activity_logs_path(trip)

      expect(response).to have_http_status(:success)
    end
  end
end
