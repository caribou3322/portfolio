
require "digest"

class TripMembersController < ApplicationController
  before_action :set_trip, only: [:new, :create]

  def new
    @trip_member = @trip.trip_members.build
  end

  def create
    @trip_member = @trip.trip_members.build(trip_member_params)

    # ゲスト専用の認証トークンを生成
    session_token = SecureRandom.urlsafe_base64(32)

    # データベースにはハッシュ値を保存
    @trip_member.session_token_digest =
      Digest::SHA256.hexdigest(session_token)

    if @trip_member.save
      # ブラウザには暗号化Cookieとして保存
      cookies.encrypted["trip_member_#{@trip.id}"] = {
        value: session_token,
        expires: 1.year.from_now,
        httponly: true,
        same_site: :lax
      }

      redirect_to guest_trip_path(@trip), notice: "旅行に参加しました！"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @trip = Trip.find(params[:id])

    # Cookieからゲストの認証トークンを取得
    session_token = cookies.encrypted["trip_member_#{@trip.id}"]

    if session_token.blank?
      redirect_to join_trip_path(@trip.invite_token),
                  alert: "この旅行への参加が必要です。"
      return
    end

    # トークンをハッシュ化して参加者を確認
    token_digest = Digest::SHA256.hexdigest(session_token)

    @trip_member = @trip.trip_members.find_by(
      session_token_digest: token_digest
    )

    unless @trip_member
      redirect_to join_trip_path(@trip.invite_token),
                  alert: "参加者情報を確認できませんでした。"
    end
  end

  private

  def set_trip
    @trip = Trip.find_by!(invite_token: params[:invite_token])
  end

  def trip_member_params
    params.require(:trip_member).permit(:nickname)
  end
end
