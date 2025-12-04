# frozen_string_literal: true

FactoryBot.define do
  factory :snippet do
    text { "Sample text content" }
    summary { "Sample summary" }
  end
end

