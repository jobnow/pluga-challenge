# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Snippets API", type: :request do
  describe "POST /snippets" do
    let(:text) { "This is a sample text that needs to be summarized." }
    let(:params) { { text: text } }

    before do
      ENV["AI_PROVIDER"] = "openai"
      ENV["OPENAI_API_KEY"] = "test-key"
    end

    after do
      ENV.delete("AI_PROVIDER")
      ENV.delete("OPENAI_API_KEY")
    end

    context "with valid text" do
      it "creates a snippet with AI-generated summary" do
        stub_request(:post, "https://api.openai.com/v1/chat/completions")
          .to_return(
            status: 200,
            body: {
              choices: [
                {
                  message: {
                    content: "A summary of the text"
                  }
                }
              ]
            }.to_json,
            headers: { "Content-Type" => "application/json" }
          )

        expect do
          post "/snippets", params: params, as: :json
        end.to change(Snippet, :count).by(1)

        expect(response).to have_http_status(:created)
        json_response = JSON.parse(response.body)
        expect(json_response["text"]).to eq(text)
        expect(json_response["summary"]).to eq("A summary of the text")
        expect(json_response["id"]).to be_present
      end
    end

    context "with invalid text" do
      it "returns validation errors" do
        post "/snippets", params: { text: "" }, as: :json

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = JSON.parse(response.body)
        expect(json_response["errors"]).to be_present
      end
    end

    context "when AI service fails" do
      it "returns service unavailable error" do
        stub_request(:post, "https://api.openai.com/v1/chat/completions")
          .to_return(status: 500, body: { error: "API error" }.to_json)

        post "/snippets", params: params, as: :json

        expect(response).to have_http_status(:service_unavailable)
        json_response = JSON.parse(response.body)
        expect(json_response["error"]).to include("Failed to generate summary")
      end
    end
  end

  describe "GET /snippets/:id" do
    let(:snippet) { create(:snippet, text: "Sample text", summary: "Sample summary") }

    it "returns the snippet" do
      get "/snippets/#{snippet.id}"

      expect(response).to have_http_status(:ok)
      json_response = JSON.parse(response.body)
      expect(json_response["id"]).to eq(snippet.id)
      expect(json_response["text"]).to eq("Sample text")
      expect(json_response["summary"]).to eq("Sample summary")
    end

    it "returns 404 for non-existent snippet" do
      get "/snippets/99999"

      expect(response).to have_http_status(:not_found)
      json_response = JSON.parse(response.body)
      expect(json_response["error"]).to eq("Snippet not found")
    end
  end

  describe "GET /snippets" do
    it "returns all snippets" do
      snippet1 = create(:snippet, text: "Text 1", summary: "Summary 1")
      snippet2 = create(:snippet, text: "Text 2", summary: "Summary 2")

      get "/snippets"

      expect(response).to have_http_status(:ok)
      json_response = JSON.parse(response.body)
      expect(json_response.length).to eq(2)
      expect(json_response.map { |s| s["id"] }).to contain_exactly(snippet1.id, snippet2.id)
    end
  end
end

