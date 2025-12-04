# frozen_string_literal: true

class Snippet < ApplicationRecord
  validates :text, presence: true
  validates :summary, presence: true
end

