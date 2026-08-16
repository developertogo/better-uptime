# frozen_string_literal: true

class ApiKey < ApplicationRecord
  include SoftDeletable
  belongs_to :team

  validates :name, presence: true
  validates :token_prefix, presence: true
  validates :token_digest, presence: true

  def self.generate_for(team, name:)
    raw_token = "bu_#{SecureRandom.hex(24)}"
    prefix = raw_token[0..8]
    digest = Digest::SHA256.hexdigest(raw_token)

    api_key = create!(
      team: team,
      name: name,
      token_prefix: prefix,
      token_digest: digest
    )

    [api_key, raw_token]
  end

  def self.authenticate(raw_token)
    return nil if raw_token.blank?
    digest = Digest::SHA256.hexdigest(raw_token)
    key = find_by(token_digest: digest)
    key&.touch(:last_used_at)
    key&.team
  end
end
