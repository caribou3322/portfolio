
class ExpenseDriver < ApplicationRecord
  belongs_to :expense
  belongs_to :trip_member

  validates :trip_member_id, uniqueness: { scope: :expense_id }

  validate :trip_member_must_belong_to_expense_trip

  private

  def trip_member_must_belong_to_expense_trip
    return if expense.blank? || trip_member.blank?
    return if expense.trip_id == trip_member.trip_id

    errors.add(:trip_member, "は同じ旅行の参加者を選択してください")
  end
end
