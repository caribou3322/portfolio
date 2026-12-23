
require 'rails_helper'

RSpec.describe "Settlements", type: :request do
  let(:user) do
    User.create!(
      name: "テストユーザー",
      email: "settlements_test@example.com",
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

  before do
    sign_in user
  end

  describe "GET /show" do
    it "精算結果画面を表示できる" do
      get trip_settlement_path(trip)

      expect(response).to have_http_status(:success)
    end
  end
end
