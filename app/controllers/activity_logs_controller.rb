class ActivityLogsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_trip

  def index
    @activity_logs = @trip.activity_logs
                          .includes(:actor_trip_member)
                          .order(created_at: :desc)
  end

  private

  def set_trip
    @trip = current_user.owned_trips.find(params[:trip_id])
  end
end