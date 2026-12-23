
class Expense < ApplicationRecord
  belongs_to :trip
  belongs_to :payer_trip_member,
             class_name: "TripMember"

  has_many :expense_drivers,
           dependent: :destroy,
           inverse_of: :expense

  has_many :drivers,
         through: :expense_drivers,
         source: :trip_member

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

    drivers.each do |driver|
      next if driver.trip_id == trip_id

      errors.add(:base, "運転手は同じ旅行の参加者を選択してください")
    end
  end
end
