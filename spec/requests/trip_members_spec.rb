
require 'rails_helper'

RSpec.describe "TripMembers", type: :request do
  let(:user) do
    User.create!(
      name: "テストオーナー",
      email: "trip_members_test@example.com",
      password: "password123"
    )
  end

  let(:trip) do
    Trip.create!(
      owner: user,
      title: "テスト旅行",
      start_date: Date.new(2026, 12, 1),
      end_date: Date.new(2026, 12, 3)
    )
  end

  describe "GET /new" do
    it "招待URLから参加画面を表示できる" do
      get join_trip_path(trip.invite_token)

      expect(response).to have_http_status(:success)
    end
  end
end
