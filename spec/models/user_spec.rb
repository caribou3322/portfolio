
require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'associations' do
    it '旅行の所有者として複数の旅行を持てる' do
      association = described_class.reflect_on_association(:owned_trips)

      expect(association.macro).to eq(:has_many)
      expect(association.options[:class_name]).to eq('Trip')
      expect(association.options[:foreign_key]).to eq(:owner_id)
    end

    it '複数の旅行参加者を持てる' do
      association = described_class.reflect_on_association(:trip_members)

      expect(association.macro).to eq(:has_many)
    end
  end
end
