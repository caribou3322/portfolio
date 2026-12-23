
class SettlementsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_trip

  
  def show
    @result = SettlementService.new(@trip).call
    @balances = @result[:balances]
    @transfers = @result[:transfers]
    @members_by_id = @trip.trip_members.index_by(&:id)
  rescue ArgumentError => e
    flash.now[:alert] = e.message
    @balances = {}
    @transfers = []
    @members_by_id = {}
  end

  private

  def set_trip
    @trip = current_user.owned_trips.find(params[:trip_id])
  end
end
