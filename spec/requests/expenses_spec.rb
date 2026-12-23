
require 'rails_helper'

RSpec.describe "Expenses", type: :request do
  let(:user) do
    User.create!(
      name: "テストユーザー",
      email: "expenses_test@example.com",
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

  let!(:member) do
    TripMember.create!(
      trip: trip,
      nickname: "テスト参加者",
      session_token_digest: "expenses_test_token"
    )
  end

  before do
    sign_in user
  end

  describe "GET /index" do
    it "旅行の支出一覧を表示できる" do
      get trip_expenses_path(trip)
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /new" do
    it "支出登録画面を表示できる" do
      get new_trip_expense_path(trip)
      expect(response).to have_http_status(:success)
    end
  end
end
