
require 'rails_helper'

RSpec.describe Trip, type: :model do
  describe 'associations' do
    it '所有者としてUserに紐づく' do
      association = described_class.reflect_on_association(:owner)

      expect(association.macro).to eq(:belongs_to)
      expect(association.options[:class_name]).to eq('User')
    end

    it '複数の参加者を持てる' do
      expect(described_class.reflect_on_association(:trip_members).macro).to eq(:has_many)
    end

    it '複数の支出を持てる' do
      expect(described_class.reflect_on_association(:expenses).macro).to eq(:has_many)
    end
  end

  describe 'validations' do
    it 'タイトルが必須である' do
      expect(described_class.new(title: nil)).not_to be_valid
    end

    it '開始日が必須である' do
      expect(described_class.new(start_date: nil)).not_to be_valid
    end

    it '終了日が必須である' do
      expect(described_class.new(end_date: nil)).not_to be_valid
    end

    it '終了日は開始日以降でなければならない' do
      trip = described_class.new(
        title: '旅行',
        start_date: Date.new(2026, 12, 20),
        end_date: Date.new(2026, 12, 19)
      )

      expect(trip).not_to be_valid
      expect(trip.errors[:end_date]).to be_present
    end
  end

  describe 'invite_token' do
    it '新規作成時に招待トークンを生成する' do
      trip = described_class.new

      trip.valid?

      expect(trip.invite_token).to be_present
    end
  end
end
