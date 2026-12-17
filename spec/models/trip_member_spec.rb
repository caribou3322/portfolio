
require 'rails_helper'

RSpec.describe TripMember, type: :model do
  describe 'associations' do
    it '旅行に紐づく' do
      expect(described_class.reflect_on_association(:trip).macro).to eq(:belongs_to)
    end

    it 'Userには任意で紐づく' do
      association = described_class.reflect_on_association(:user)

      expect(association.macro).to eq(:belongs_to)
      expect(association.options[:optional]).to be(true)
    end

    it '支払った支出を持てる' do
      association = described_class.reflect_on_association(:paid_expenses)

      expect(association.macro).to eq(:has_many)
      expect(association.options[:class_name]).to eq('Expense')
    end
  end

  describe 'validations' do
    it 'ニックネームが必須である' do
      member = described_class.new(
        trip: Trip.new,
        nickname: nil,
        session_token_digest: 'a' * 64
      )

      expect(member).not_to be_valid
      expect(member.errors[:nickname]).to be_present
    end

    it 'ユーザーもゲスト認証情報もない場合は無効である' do
      member = described_class.new(
        trip: Trip.new,
        nickname: '太郎'
      )

      expect(member).not_to be_valid
      expect(member.errors[:base]).to be_present
    end

    it 'ゲスト認証情報があれば有効になる' do
      member = described_class.new(
        trip: Trip.new,
        nickname: '太郎',
        session_token_digest: 'a' * 64
      )

      expect(member).to be_valid
    end
  end
end
