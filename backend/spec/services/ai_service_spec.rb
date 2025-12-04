# frozen_string_literal: true

require "rails_helper"

RSpec.describe AIService do
  describe ".generate_summary" do
    let(:text) { "This is a long text that needs to be summarized." }

    context "with OpenAI" do
      before do
        ENV["AI_PROVIDER"] = "openai"
        ENV["OPENAI_API_KEY"] = "test-key"
      end

      after do
        ENV.delete("AI_PROVIDER")
        ENV.delete("OPENAI_API_KEY")
      end

      it "generates a summary using OpenAI API" do
        stub_request(:post, "https://api.openai.com/v1/chat/completions")
          .with(
            headers: { "Authorization" => "Bearer test-key" },
            body: hash_including(
              model: "gpt-3.5-turbo",
              messages: array_including(
                hash_including(role: "user")
              )
            )
          )
          .to_return(
            status: 200,
            body: {
              choices: [
                {
                  message: {
                    content: "This is a summary"
                  }
                }
              ]
            }.to_json,
            headers: { "Content-Type" => "application/json" }
          )

        summary = described_class.generate_summary(text)
        expect(summary).to eq("This is a summary")
      end

      it "raises an error when API call fails" do
        stub_request(:post, "https://api.openai.com/v1/chat/completions")
          .to_return(status: 500, body: { error: "Internal error" }.to_json)

        expect { described_class.generate_summary(text) }
          .to raise_error(AIService::Error, /OpenAI API error/)
      end
    end

    context "with Gemini" do
      before do
        ENV["AI_PROVIDER"] = "gemini"
        ENV["GEMINI_API_KEY"] = "test-key"
      end

      after do
        ENV.delete("AI_PROVIDER")
        ENV.delete("GEMINI_API_KEY")
      end

      it "generates a summary using Gemini API" do
        stub_request(:post, /generativelanguage\.googleapis\.com/)
          .to_return(
            status: 200,
            body: {
              candidates: [
                {
                  content: {
                    parts: [
                      { text: "This is a summary" }
                    ]
                  }
                }
              ]
            }.to_json,
            headers: { "Content-Type" => "application/json" }
          )

        summary = described_class.generate_summary(text)
        expect(summary).to eq("This is a summary")
      end

      it "raises an error when API call fails" do
        stub_request(:post, /generativelanguage\.googleapis\.com/)
          .to_return(status: 500, body: { error: "Internal error" }.to_json)

        expect { described_class.generate_summary(text) }
          .to raise_error(AIService::Error, /Gemini API error/)
      end
    end
  end
end

