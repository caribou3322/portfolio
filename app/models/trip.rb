
class Trip < ApplicationRecord
  belongs_to :owner,
             class_name: "User",
             foreign_key: :owner_id

  has_many :trip_members, dependent: :destroy
  has_many :expenses, dependent: :destroy
  has_many :activity_logs, dependent: :destroy

  validates :title, presence: true
  validates :invite_token, presence: true, uniqueness: true
  validates :start_date, presence: true
  validates :end_date, presence: true

  validate :end_date_must_be_after_or_equal_to_start_date

  before_validation :generate_invite_token, on: :create

  private

  def generate_invite_token
    self.invite_token ||= SecureRandom.urlsafe_base64(32)
  end

  def end_date_must_be_after_or_equal_to_start_date
    return if start_date.blank? || end_date.blank?
    return if end_date >= start_date

    errors.add(:end_date, "は開始日以降にしてください")
  end
end
