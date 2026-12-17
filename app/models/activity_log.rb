
class ActivityLog < ApplicationRecord
  belongs_to :trip
  belongs_to :actor_trip_member,
             class_name: "TripMember"

  validates :action_type, inclusion: { in: %w[create update delete] }
  validates :target_title, presence: true

  # 操作履歴は作成後に変更・削除できないようにする
  before_update { raise ActiveRecord::ReadOnlyRecord }
  before_destroy { raise ActiveRecord::ReadOnlyRecord }
end
