# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, type: :model do
  let(:team) { Team.create!(name: "Acme Corp") }

  describe "validations & security" do
    it "is valid with proper email, password, and team" do
      user = described_class.new(
        team: team,
        email: "alex@acme.com",
        password: "securepassword123",
        first_name: "Alex",
        last_name: "Rivera",
        role: "admin"
      )
      expect(user).to be_valid
      expect(user.initials).to eq("AR")
      expect(user.admin_or_owner?).to be true
    end

    it "validates uniqueness of email" do
      described_class.create!(
        team: team,
        email: "alex@acme.com",
        password: "securepassword123",
        first_name: "Alex",
        last_name: "Rivera"
      )

      duplicate = described_class.new(
        team: team,
        email: "alex@acme.com",
        password: "anotherpassword",
        first_name: "Alex",
        last_name: "Rivera"
      )
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:email]).to include("has already been taken")
    end
  end

  describe "ApiKey Generation" do
    it "generates and authenticates raw API tokens" do
      api_key, raw_token = ApiKey.generate_for(team, name: "CI Pipeline Token")
      expect(api_key).to be_persisted
      expect(raw_token).to start_with("bu_")

      authenticated_team = ApiKey.authenticate(raw_token)
      expect(authenticated_team).to eq(team)
    end
  end
end
