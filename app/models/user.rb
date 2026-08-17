# frozen_string_literal: true

class User < ApplicationRecord
  has_secure_password

  belongs_to :team
  has_many :team_memberships, dependent: :destroy

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }, length: { maximum: 150 }
  validates :first_name, presence: true, length: { minimum: 1, maximum: 50 }, format: { with: ::Security::InputSanitizer::NAME_FORMAT, message: "is an invalid entry" }
  validates :last_name, presence: true, length: { minimum: 1, maximum: 50 }, format: { with: ::Security::InputSanitizer::NAME_FORMAT, message: "is an invalid entry" }
  validates :role, inclusion: { in: %w[owner admin member viewer] }

  # Password strength policy (min 8 chars, at least 1 uppercase, 1 lowercase, 1 number, 1 special character)
  PASSWORD_COMPLEXITY_REGEX = /\A(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[!@#$%^&*()_+\-=\[\]{};':"\\|,.<>\/?]).{8,72}\z/
  validates :password, format: {
    with: PASSWORD_COMPLEXITY_REGEX,
    message: "is an invalid entry"
  }, if: -> { password.present? }

  validate :validate_phone_and_timezone

  before_validation :sanitize_user_inputs

  private

  def validate_phone_and_timezone
    if phone_number.present? && !::Security::InputSanitizer.valid_phone_number?(phone_number)
      errors.add(:phone_number, "is an invalid entry")
    end

    if time_zone.present? && !::Security::InputSanitizer.valid_timezone?(time_zone)
      errors.add(:time_zone, "is an invalid entry")
    end
  end

  def sanitize_user_inputs
    self.first_name = ::Security::InputSanitizer.sanitize_text(first_name) if first_name.present?
    self.last_name = ::Security::InputSanitizer.sanitize_text(last_name) if last_name.present?
    self.time_zone = ::Security::InputSanitizer.sanitize_text(time_zone) if time_zone.present?
    self.phone_number = ::Security::InputSanitizer.sanitize_text(phone_number) if phone_number.present?
  end

  public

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
