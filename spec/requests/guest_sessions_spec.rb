
require "rails_helper"

RSpec.describe "GuestSessions", type: :request do
  describe "POST /guest_login" do
    let!(:demo_user) do
      User.create!(
        name: "デモユーザー",
        email: "demo@example.com",
        password: "password123"
      )
    end

    it "デモユーザーでログインして旅行一覧へ移動する" do
      post guest_login_path

      expect(response).to redirect_to(trips_path)
      expect(response).to have_http_status(:redirect)
    end

    it "デモユーザーが存在しない場合はログイン画面へ戻る" do
      demo_user.destroy!

      post guest_login_path

      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to eq("デモアカウントが見つかりません。")
    end
  end
end
