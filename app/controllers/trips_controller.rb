
class TripsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_trip, only: [:edit, :update, :destroy, :invite]

  def index
    @trips = current_user.owned_trips.order(created_at: :desc)
  end

  def new
    @trip = current_user.owned_trips.build
  end

  
  def create
    @trip = current_user.owned_trips.build(trip_params)

    begin
      ActiveRecord::Base.transaction do
        @trip.save!

        @trip.trip_members.create!(
          user: current_user,
          nickname: current_user.name
        )
      end

      redirect_to trips_path, notice: "旅行を作成しました！"

    rescue ActiveRecord::RecordInvalid
      render :new, status: :unprocessable_entity
    end
  end


  def edit
  end

  def update
    if @trip.update(trip_params)
      redirect_to trips_path, notice: "旅行を更新しました！"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @trip.destroy
      redirect_to trips_path, notice: "旅行を削除しました！"
    else
      redirect_to trips_path, alert: "旅行を削除できませんでした。"
    end
  end

  def invite
    @invite_url = join_trip_url(invite_token: @trip.invite_token)
    @trip_members = @trip.trip_members.order(created_at: :asc)
  end

  private

  def set_trip
    @trip = current_user.owned_trips.find(params[:id])
  end

  def trip_params
    params.require(:trip).permit(:title, :start_date, :end_date)
  end
end
