
require 'rails_helper'

RSpec.describe ActivityLog, type: :model do
  describe 'associations' do
    it '旅行に紐づく' do
      expect(described_class.reflect_on_association(:trip).macro).to eq(:belongs_to)
    end

    it '操作した参加者に紐づく' do
      association = described_class.reflect_on_association(:actor_trip_member)

      expect(association.macro).to eq(:belongs_to)
      expect(association.options[:class_name]).to eq('TripMember')
    end
  end

  describe 'validations' do
    it '操作種別はcreate、update、deleteのいずれかである' do
      validator = described_class.validators_on(:action_type)
        .find { |item| item.is_a?(ActiveModel::Validations::InclusionValidator) }

      expect(validator.options[:in]).to eq(%w[create update delete])
    end

    it '対象タイトルが必須である' do
      expect(described_class.validators_on(:target_title))
        .to include(an_instance_of(ActiveRecord::Validations::PresenceValidator))
    end
  end

  describe 'read only' do
    it '更新を禁止するコールバックが設定されている' do
      expect(described_class._update_callbacks.map(&:filter))
        .to include(an_instance_of(Proc))
    end

    it '削除を禁止するコールバックが設定されている' do
      expect(described_class._destroy_callbacks.map(&:filter))
        .to include(an_instance_of(Proc))
    end
  end
end
