# frozen_string_literal: true

class User < ApplicationRecord
  has_secure_password

  belongs_to :team
  has_many :team_memberships, dependent: :destroy

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :role, inclusion: { in: %w[owner admin member viewer] }

  def full_name
    "#{first_name} #{last_name}".strip
  end

  def initials
    "#{first_name[0]}#{last_name[0]}".upcase
  end

  def admin_or_owner?
    %w[owner admin].include?(role)
  end

  def enable_totp!
    update!(totp_enabled: true, totp_secret: (totp_secret.presence || SecureRandom.hex(16)))
  end

  def disable_totp!
    update!(totp_enabled: false)
  end

  def totp_provisioning_uri
    "otpauth://totp/BetterUptime:#{email}?secret=#{totp_secret}&issuer=BetterUptime"
  end
end
