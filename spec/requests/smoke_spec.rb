# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Smoke test", type: :request do
  it "responds successfully" do
    get "/"

    expect(response).to have_http_status(302).or have_http_status(:no_content)
  end
end
