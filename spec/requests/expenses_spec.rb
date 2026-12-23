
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
      user: user,
      nickname: "テストユーザー"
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

  describe "POST /create" do
    it "支出を登録すると操作履歴も作成される" do
      expect {
        post trip_expenses_path(trip), params: {
          expense: {
            title: "テスト食事代",
            amount: 3000,
            memo: "テストメモ",
            payer_trip_member_id: member.id
          }
        }
      }.to change(Expense, :count).by(1)
        .and change(ActivityLog, :count).by(1)

      log = ActivityLog.last

      expect(log.action_type).to eq("create")
      expect(log.target_title).to eq("テスト食事代")
    end
  end

  describe "PATCH /update" do
    it "支出を更新すると操作履歴も作成される" do
      expense = trip.expenses.create!(
        title: "更新前の食事代",
        amount: 3000,
        memo: "更新前",
        payer_trip_member: member
      )

      expect {
        patch trip_expense_path(trip, expense), params: {
          expense: {
            title: "更新後の食事代",
            amount: 4000,
            memo: "更新後",
            payer_trip_member_id: member.id
          }
        }
      }.to change(ActivityLog, :count).by(1)

      log = ActivityLog.last

      expect(log.action_type).to eq("update")
      expect(log.target_title).to eq("更新後の食事代")
    end
  end

  describe "DELETE /destroy" do
    it "支出を削除すると操作履歴も作成される" do
      expense = trip.expenses.create!(
        title: "削除する食事代",
        amount: 3000,
        memo: "削除テスト",
        payer_trip_member: member
      )

      expect {
        delete trip_expense_path(trip, expense)
      }.to change(Expense, :count).by(-1)
        .and change(ActivityLog, :count).by(1)

      log = ActivityLog.last

      expect(log.action_type).to eq("delete")
      expect(log.target_title).to eq("削除する食事代")
    end
  end
end
