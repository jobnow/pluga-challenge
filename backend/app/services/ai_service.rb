# frozen_string_literal: true

class AIService
  class Error < StandardError; end

  def self.generate_summary(text)
    new.generate_summary(text)
  end

  def generate_summary(text)
    provider = ENV.fetch("AI_PROVIDER", "openai").downcase

    case provider
    when "openai"
      generate_with_openai(text)
    when "gemini"
      generate_with_gemini(text)
    else
      raise Error, "Unsupported AI provider: #{provider}"
    end
  end

  private

  def generate_with_openai(text)
    api_key = ENV.fetch("OPENAI_API_KEY")
    client = Faraday.new(url: "https://api.openai.com") do |conn|
      conn.request :json
      conn.response :json
      conn.adapter Faraday.default_adapter
    end

    response = client.post("/v1/chat/completions") do |req|
      req.headers["Authorization"] = "Bearer #{api_key}"
      req.body = {
        model: "gpt-3.5-turbo",
        messages: [
          {
            role: "system",
            content: "You are a helpful assistant that creates concise summaries of text content. Always respond with a brief summary in the same language as the input."
          },
          {
            role: "user",
            content: "Please provide a concise summary of the following text:\n\n#{text}"
          }
        ],
        max_tokens: 150,
        temperature: 0.7
      }
    end

    raise Error, "OpenAI API error: #{response.body}" unless response.success?

    response.body.dig("choices", 0, "message", "content")&.strip ||
      raise(Error, "Invalid response from OpenAI API")
  end

  def generate_with_gemini(text)
    api_key = ENV.fetch("GEMINI_API_KEY")
    client = Faraday.new(url: "https://generativelanguage.googleapis.com") do |conn|
      conn.request :json
      conn.response :json
      conn.adapter Faraday.default_adapter
    end

    response = client.post("/v1beta/models/gemini-pro:generateContent?key=#{api_key}") do |req|
      req.body = {
        contents: [
          {
            parts: [
              {
                text: "Please provide a concise summary of the following text:\n\n#{text}"
              }
            ]
          }
        ],
        generationConfig: {
          maxOutputTokens: 150,
          temperature: 0.7
        }
      }
    end

    raise Error, "Gemini API error: #{response.body}" unless response.success?

    response.body.dig("candidates", 0, "content", "parts", 0, "text")&.strip ||
      raise(Error, "Invalid response from Gemini API")
  end
end

