
class SettlementService
  def initialize(trip)
    @trip = trip
  end

  def call
    members = @trip.trip_members.order(:id).to_a

    # 参加者IDをキーにして収支を管理
    balances = members.index_with { 0 }
                     .transform_keys(&:id)

    expenses = @trip.expenses.includes(
      :payer_trip_member,
      :drivers
    )

    expenses.each do |expense|
      excluded_ids = expense.drivers.map(&:id)

      participants = members.reject do |member|
        excluded_ids.include?(member.id)
      end

      if participants.empty?
        raise ArgumentError,
              "「#{expense.title}」の割り勘対象者がいません"
      end

      # 支払った人に支払額を加算
      payer_id = expense.payer_trip_member_id
      balances[payer_id] += expense.amount

      # 割り勘金額を計算
      base_amount, remainder = expense.amount.divmod(participants.size)

      participants.each_with_index do |member, index|
        share = base_amount
        share += 1 if index < remainder

        balances[member.id] -= share
      end
    end

    {
      balances: balances,
      transfers: calculate_transfers(balances, members)
    }
  end

  private

  def calculate_transfers(balances, members)
    creditors = balances.select { |_, amount| amount > 0 }.to_a
    debtors = balances.select { |_, amount| amount < 0 }.to_a

    transfers = []

    until debtors.empty? || creditors.empty?
      debtor_id, debt = debtors.first
      creditor_id, credit = creditors.first

      amount = [debt.abs, credit].min

      transfers << {
        from: members.find { |member| member.id == debtor_id },
        to: members.find { |member| member.id == creditor_id },
        amount: amount
      }

      debtors[0][1] += amount
      creditors[0][1] -= amount

      debtors.shift if debtors[0][1] == 0
      creditors.shift if creditors[0][1] == 0
    end

    transfers
  end
end
