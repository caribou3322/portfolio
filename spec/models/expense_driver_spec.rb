
require 'rails_helper'

RSpec.describe ExpenseDriver, type: :model do
  describe 'associations' do
    it '支出に紐づく' do
      expect(described_class.reflect_on_association(:expense).macro).to eq(:belongs_to)
    end

    it '旅行参加者に紐づく' do
      expect(described_class.reflect_on_association(:trip_member).macro).to eq(:belongs_to)
    end
  end

  describe 'validations' do
    it '同じ支出に同じ参加者を重複登録できない' do
      association = described_class.validators_on(:trip_member_id)

      expect(association.map(&:class)).to include(ActiveRecord::Validations::UniquenessValidator)
      expect(association.first.options[:scope]).to eq(:expense_id)
    end

    it '別の旅行の参加者は登録できない' do
      trip_a = Trip.new(id: 1)
      trip_b = Trip.new(id: 2)

      expense = Expense.new(
        trip: trip_a,
        title: '食事代',
        amount: 1000
      )

      member = TripMember.new(
        trip: trip_b,
        nickname: '太郎',
        session_token_digest: 'a' * 64
      )

      expense_driver = described_class.new(
        expense: expense,
        trip_member: member
      )

      expect(expense_driver).not_to be_valid
      expect(expense_driver.errors[:trip_member]).to be_present
    end
  end
end
