
require "rails_helper"

RSpec.describe SettlementService do
  let(:user) do
    User.create!(
      name: "テストオーナー",
      email: "settlement_test@example.com",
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

  let(:member_a) do
    TripMember.create!(
      trip: trip,
      nickname: "太郎",
      session_token_digest: "test_token_a"
    )
  end

  let(:member_b) do
    TripMember.create!(
      trip: trip,
      nickname: "花子",
      session_token_digest: "test_token_b"
    )
  end

  let(:member_c) do
    TripMember.create!(
      trip: trip,
      nickname: "次郎",
      session_token_digest: "test_token_c"
    )
  end

  describe "#call" do
    before do
      member_a
      member_b
      member_c
    end

    it "全員で割り勘した場合の収支を正しく計算する" do
      Expense.create!(
        trip: trip,
        payer_trip_member: member_a,
        title: "昼食代",
        amount: 3000
      )

      result = described_class.new(trip).call

      expect(result[:balances][member_a.id]).to eq(2000)
      expect(result[:balances][member_b.id]).to eq(-1000)
      expect(result[:balances][member_c.id]).to eq(-1000)
    end

    it "ドライバーを除外して割り勘する" do
      expense = Expense.create!(
        trip: trip,
        payer_trip_member: member_a,
        title: "ガソリン代",
        amount: 3000
      )

      ExpenseDriver.create!(
        expense: expense,
        trip_member: member_c
      )

      result = described_class.new(trip).call

      expect(result[:balances][member_a.id]).to eq(1500)
      expect(result[:balances][member_b.id]).to eq(-1500)
      expect(result[:balances][member_c.id]).to eq(0)
    end

    it "1円単位の端数も正しく計算する" do
      Expense.create!(
        trip: trip,
        payer_trip_member: member_a,
        title: "買い物代",
        amount: 1000
      )

      result = described_class.new(trip).call

      expect(result[:balances][member_a.id]).to eq(666)
      expect(result[:balances][member_b.id]).to eq(-333)
      expect(result[:balances][member_c.id]).to eq(-333)
    end

    it "全員が除外された場合はエラーにする" do
      expense = Expense.create!(
        trip: trip,
        payer_trip_member: member_a,
        title: "テスト代",
        amount: 3000
      )

      [member_a, member_b, member_c].each do |member|
        ExpenseDriver.create!(
          expense: expense,
          trip_member: member
        )
      end

      expect {
        described_class.new(trip).call
      }.to raise_error(ArgumentError, /割り勘対象者がいません/)
    end
    it "送金回数を正しく計算する" do
      Expense.create!(
        trip: trip,
        payer_trip_member: member_a,
        title: "昼食代",
        amount: 3000
      )

      result = described_class.new(trip).call

      expect(result[:transfers].size).to eq(2)
    end
  end
end
