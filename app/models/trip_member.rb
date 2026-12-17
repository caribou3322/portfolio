
class TripMember < ApplicationRecord
  belongs_to :trip
  belongs_to :user, optional: true

  has_many :paid_expenses,
           class_name: "Expense",
           foreign_key: :payer_trip_member_id,
           dependent: :restrict_with_error

  has_many :expense_drivers, dependent: :destroy
  has_many :activity_logs,
           foreign_key: :actor_trip_member_id,
           dependent: :restrict_with_error

  validates :nickname, presence: true
  validates :session_token_digest, uniqueness: true,
                                  allow_nil: true

  validate :user_or_guest_token_must_exist

  private

  def user_or_guest_token_must_exist
    return if user.present? || session_token_digest.present?

    errors.add(:base, "ユーザーまたはゲスト認証情報が必要です")
  end
end
