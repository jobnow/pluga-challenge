# frozen_string_literal: true

require "rails_helper"

RSpec.describe Snippet, type: :model do
  describe "validations" do
    it { is_expected.to validate_presence_of(:text) }
    it { is_expected.to validate_presence_of(:summary) }
  end
end

