
class ExpensesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_trip
  before_action :set_expense, only: [:edit, :update, :destroy]

  def index
    @expenses = @trip.expenses.order(created_at: :desc)
  end

  def new
    @expense = @trip.expenses.build
    @trip_members = @trip.trip_members
  end

  def create
    driver_ids = params.dig(:expense, :driver_ids) || []

    @expense = @trip.expenses.build(expense_params)
    @trip_members = @trip.trip_members

    ActiveRecord::Base.transaction do
      @expense.save!

      driver_ids.reject(&:blank?).uniq.each do |id|
        ExpenseDriver.create!(
          expense_id: @expense.id,
          trip_member_id: id
        )
      end
    end

    redirect_to trip_expenses_path(@trip),
                notice: "支出を登録しました！"
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error(e.message)
    @trip_members = @trip.trip_members
    render :new, status: :unprocessable_entity
  end

  def edit
    @trip_members = @trip.trip_members
  end

  def update
    driver_ids = params.dig(:expense, :driver_ids) || []
    @trip_members = @trip.trip_members

    ActiveRecord::Base.transaction do
      @expense.update!(expense_params)
      @expense.expense_drivers.destroy_all

      driver_ids.reject(&:blank?).uniq.each do |id|
        ExpenseDriver.create!(
          expense_id: @expense.id,
          trip_member_id: id
        )
      end
    end

    redirect_to trip_expenses_path(@trip),
                notice: "支出を更新しました！"
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error(e.message)
    render :edit, status: :unprocessable_entity
  end

  def destroy
    @expense.destroy

    redirect_to trip_expenses_path(@trip),
                notice: "支出を削除しました！"
  end

  private

  def set_trip
    @trip = current_user.owned_trips.find(params[:trip_id])
  end

  def set_expense
    @expense = @trip.expenses.find(params[:id])
  end

  def expense_params
    params.require(:expense).permit(
      :title,
      :amount,
      :memo,
      :payer_trip_member_id
    )
  end
end
