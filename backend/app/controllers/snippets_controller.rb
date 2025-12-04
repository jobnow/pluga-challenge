# frozen_string_literal: true

class SnippetsController < ApplicationController
  before_action :set_snippet, only: [:show]

  def index
    @snippets = Snippet.order(created_at: :desc)
    render json: @snippets.map { |s| { id: s.id, text: s.text, summary: s.summary } }
  end

  def show
    render json: { id: @snippet.id, text: @snippet.text, summary: @snippet.summary }
  end

  def create
    @snippet = Snippet.new(text: snippet_params[:text])

    begin
      @snippet.summary = AIService.generate_summary(@snippet.text)
      if @snippet.save
        render json: { id: @snippet.id, text: @snippet.text, summary: @snippet.summary }, status: :created
      else
        render json: { errors: @snippet.errors.full_messages }, status: :unprocessable_entity
      end
    rescue AIService::Error => e
      render json: { error: "Failed to generate summary: #{e.message}" }, status: :service_unavailable
    end
  end

  private

  def set_snippet
    @snippet = Snippet.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Snippet not found" }, status: :not_found
  end

  def snippet_params
    params.permit(:text)
  end
end

