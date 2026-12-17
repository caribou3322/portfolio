
require 'rails_helper'

RSpec.describe Expense, type: :model do
  describe 'associations' do
    it '旅行に紐づく' do
      expect(described_class.reflect_on_association(:trip).macro).to eq(:belongs_to)
    end

    it '支払者に紐づく' do
      association = described_class.reflect_on_association(:payer_trip_member)

      expect(association.macro).to eq(:belongs_to)
      expect(association.options[:class_name]).to eq('TripMember')
    end

    it '運転手の除外情報を複数持てる' do
      expect(described_class.reflect_on_association(:expense_drivers).macro).to eq(:has_many)
    end
  end

  describe 'validations' do
    it 'タイトルが必須である' do
      expense = described_class.new(title: nil, amount: 1000)

      expect(expense).not_to be_valid
      expect(expense.errors[:title]).to be_present
    end

    it '金額は1以上の整数でなければならない' do
      expense = described_class.new(title: '食事代', amount: 0)

      expect(expense).not_to be_valid
      expect(expense.errors[:amount]).to be_present
    end

    it '金額に小数は指定できない' do
      expense = described_class.new(title: '食事代', amount: 1000.5)

      expect(expense).not_to be_valid
    end

    it '支払者が別の旅行の参加者なら無効である' do
      trip_a = Trip.new(id: 1)
      trip_b = Trip.new(id: 2)
      payer = TripMember.new(trip: trip_b, nickname: '太郎', session_token_digest: 'a' * 64)

      expense = described_class.new(
        trip: trip_a,
        payer_trip_member: payer,
        title: '食事代',
        amount: 1000
      )

      expect(expense).not_to be_valid
      expect(expense.errors[:payer_trip_member]).to be_present
    end
  end
end
