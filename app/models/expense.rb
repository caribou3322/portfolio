
class Expense < ApplicationRecord
  belongs_to :trip
  belongs_to :payer_trip_member,
             class_name: "TripMember"

  has_many :expense_drivers, dependent: :destroy

  validates :title, presence: true
  validates :amount,
            numericality: { only_integer: true, greater_than: 0 }

  validate :payer_must_belong_to_same_trip
  validate :drivers_must_belong_to_same_trip

  private

  def payer_must_belong_to_same_trip
    return if trip.blank? || payer_trip_member.blank?
    return if payer_trip_member.trip_id == trip_id

    errors.add(:payer_trip_member, "は同じ旅行の参加者を選択してください")
  end

  def drivers_must_belong_to_same_trip
    return if trip.blank?

    expense_drivers.each do |expense_driver|
      next if expense_driver.trip_member.blank?
      next if expense_driver.trip_member.trip_id == trip_id

      errors.add(:base, "運転手は同じ旅行の参加者を選択してください")
    end
  end
end
