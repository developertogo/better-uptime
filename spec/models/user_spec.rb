# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, type: :model do
  let(:team) { Team.create!(name: "Acme Corp") }

  describe "validations & security" do
    it "is valid with proper email, password, and team" do
      user = described_class.new(
        team: team,
        email: "alex@acme.com",
        password: "Password123!",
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
        password: "Password123!",
        first_name: "Alex",
        last_name: "Rivera"
      )

      duplicate = described_class.new(
        team: team,
        email: "alex@acme.com",
        password: "Password123!",
        first_name: "Alex",
        last_name: "Rivera"
      )
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:email]).to include("has already been taken")
    end

    it "enforces password complexity (min 8 chars, 1 uppercase, 1 lowercase, 1 digit, 1 special character)" do
      weak_user = described_class.new(
        team: team,
        email: "weak@acme.com",
        password: "short",
        first_name: "Weak",
        last_name: "User"
      )
      expect(weak_user).not_to be_valid
      expect(weak_user.errors[:password]).to be_present

      no_symbol_user = described_class.new(
        team: team,
        email: "nosymbol@acme.com",
        password: "Password123",
        first_name: "No",
        last_name: "Symbol"
      )
      expect(no_symbol_user).not_to be_valid
      expect(no_symbol_user.errors[:password]).to be_present

      strong_user = described_class.new(
        team: team,
        email: "strong@acme.com",
        password: "ComplexPassword99!",
        first_name: "Strong",
        last_name: "User"
      )
      expect(strong_user).to be_valid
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
