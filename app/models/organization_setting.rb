class OrganizationSetting < ApplicationRecord
  belongs_to :team

  validates :company_name, presence: true, length: { maximum: 100 }
  validates :billing_email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :logo_url, length: { maximum: 2048 }, allow_blank: true
  validates :slack_webhook_url, length: { maximum: 2048 }, allow_blank: true

  validate :validate_slack_webhook

  before_validation :sanitize_inputs

  private

  def validate_slack_webhook
    if slack_webhook_url.present? && !::Security::InputSanitizer.valid_http_url?(slack_webhook_url)
      errors.add(:slack_webhook_url, "is an invalid entry")
    end
  end

  def sanitize_inputs
    self.company_name = ::Security::InputSanitizer.sanitize_text(company_name) if company_name.present?
    self.billing_email = ::Security::InputSanitizer.sanitize_text(billing_email) if billing_email.present?
    self.logo_url = ::Security::InputSanitizer.sanitize_text(logo_url) if logo_url.present?
    self.slack_webhook_url = ::Security::InputSanitizer.sanitize_text(slack_webhook_url) if slack_webhook_url.present?
  end

  public
end
