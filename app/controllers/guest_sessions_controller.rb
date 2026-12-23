
class GuestSessionsController < ApplicationController
  def create
    demo_user = User.find_by(email: "demo@example.com")

    unless demo_user
      redirect_to new_user_session_path,
                  alert: "デモアカウントが見つかりません。"
      return
    end

    sign_in(:user, demo_user)

    redirect_to trips_path,
                notice: "ゲストとしてログインしました！"
  end
end
