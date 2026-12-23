
require "securerandom"
require "digest"

# ==================================
# デモ用ユーザー
# ==================================

demo_user = User.find_or_create_by!(email: "demo@example.com") do |user|
  user.name = "デモユーザー"
  user.password = SecureRandom.hex(32)
end

# ==================================
# デモ用旅行
# ==================================

demo_trip = demo_user.owned_trips.find_or_create_by!(
  title: "北海道デモ旅行"
) do |trip|
  trip.start_date = Date.current
  trip.end_date = Date.current + 2.days
end

# ==================================
# デモ用参加者
# ==================================

owner_member = demo_trip.trip_members.find_or_create_by!(
  nickname: "デモユーザー"
) do |member|
  member.user = demo_user
end

guest_member1 = demo_trip.trip_members.find_or_create_by!(
  nickname: "山田さん"
) do |member|
  member.session_token_digest =
    Digest::SHA256.hexdigest(SecureRandom.hex(32))
end

guest_member2 = demo_trip.trip_members.find_or_create_by!(
  nickname: "佐藤さん"
) do |member|
  member.session_token_digest =
    Digest::SHA256.hexdigest(SecureRandom.hex(32))
end

# ==================================
# デモ用支出
# ==================================

lunch_expense = demo_trip.expenses.find_or_create_by!(
  title: "昼食代"
) do |expense|
  expense.payer_trip_member = owner_member
  expense.amount = 6000
  expense.memo = "北海道での昼食"
end

hotel_expense = demo_trip.expenses.find_or_create_by!(
  title: "ホテル代"
) do |expense|
  expense.payer_trip_member = guest_member1
  expense.amount = 24000
  expense.memo = "2泊分の宿泊費"
end

# ==================================
# 割り勘対象者
# ==================================

[lunch_expense, hotel_expense].each do |expense|
  [owner_member, guest_member1, guest_member2].each do |member|
    expense.expense_drivers.find_or_create_by!(
      trip_member: member
    )
  end
end

puts "デモ用データの登録が完了しました！"
