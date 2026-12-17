
class User < ApplicationRecord
  # ログイン認証
  devise :database_authenticatable,
         :registerable,
         :recoverable,
         :rememberable,
         :validatable

  # 旅行の所有者
  has_many :owned_trips,
           class_name: "Trip",
           foreign_key: :owner_id,
           dependent: :destroy

  # 旅行への参加
  has_many :trip_members, dependent: :nullify
end
