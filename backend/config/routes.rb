# frozen_string_literal: true

Rails.application.routes.draw do
  resources :snippets, only: [:index, :show, :create]
end

