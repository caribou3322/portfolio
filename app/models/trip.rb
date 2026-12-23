
class Trip < ApplicationRecord
  belongs_to :owner,
             class_name: "User",
             foreign_key: :owner_id

  # 先に支出を削除
  has_many :expenses, dependent: :destroy

  # 旅行削除時は操作履歴も一括削除
  has_many :activity_logs, dependent: :delete_all

  # 最後に参加者を削除
  has_many :trip_members, dependent: :destroy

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
