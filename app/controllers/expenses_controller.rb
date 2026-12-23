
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

      # 操作した参加者（オーナー）を取得
      actor = @trip.trip_members.find_by!(user: current_user)

      # アクティビティログを記録
      ActivityLog.create!(
        trip: @trip,
        actor_trip_member: actor,
        action_type: "create",
        target_type: "Expense",
        target_id: @expense.id,
        target_title: @expense.title,
        change_details: {
          amount: @expense.amount,
          memo: @expense.memo
        }
      )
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

    # 更新前の情報を保存
    before_title = @expense.title
    before_amount = @expense.amount
    before_memo = @expense.memo

    ActiveRecord::Base.transaction do
      @expense.update!(expense_params)
      @expense.expense_drivers.destroy_all

      driver_ids.reject(&:blank?).uniq.each do |id|
        ExpenseDriver.create!(
          expense_id: @expense.id,
          trip_member_id: id
        )
      end

      actor = @trip.trip_members.find_by!(user: current_user)

      ActivityLog.create!(
        trip: @trip,
        actor_trip_member: actor,
        action_type: "update",
        target_type: "Expense",
        target_id: @expense.id,
        target_title: @expense.title,
        change_details: {
          before: {
            title: before_title,
            amount: before_amount,
            memo: before_memo
          },
          after: {
            title: @expense.title,
            amount: @expense.amount,
            memo: @expense.memo
          }
        }
      )
    end

    redirect_to trip_expenses_path(@trip),
                notice: "支出を更新しました！"

  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error(e.message)
    render :edit, status: :unprocessable_entity
  end

  def destroy
    # 削除前の情報を保存
    deleted_title = @expense.title
    deleted_amount = @expense.amount
    deleted_memo = @expense.memo
    deleted_id = @expense.id

    ActiveRecord::Base.transaction do
      actor = @trip.trip_members.find_by!(user: current_user)

      # 削除履歴を先に記録
      ActivityLog.create!(
        trip: @trip,
        actor_trip_member: actor,
        action_type: "delete",
        target_type: "Expense",
        target_id: deleted_id,
        target_title: deleted_title,
        change_details: {
          amount: deleted_amount,
          memo: deleted_memo
        }
      )

      # 支出を削除
      @expense.destroy!
    end

    redirect_to trip_expenses_path(@trip),
                notice: "支出を削除しました！"

  rescue ActiveRecord::RecordNotDestroyed => e
    Rails.logger.error(e.message)
    redirect_to trip_expenses_path(@trip),
                alert: "支出を削除できませんでした。"

  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error(e.message)
    redirect_to trip_expenses_path(@trip),
                alert: "削除履歴を保存できませんでした。"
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
