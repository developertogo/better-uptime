class SsoConfiguration < ApplicationRecord
  belongs_to :team

  validates :provider, inclusion: { in: %w[saml oidc google okta] }
  validates :idp_entity_id, length: { maximum: 255 }, allow_blank: true
  validates :idp_sso_url, length: { maximum: 2048 }, allow_blank: true

  validate :validate_sso_endpoints

  before_validation :sanitize_inputs

  private

  def validate_sso_endpoints
    if idp_entity_id.present? && !::Security::InputSanitizer.valid_entity_id?(idp_entity_id)
      errors.add(:idp_entity_id, "is an invalid entry")
    end

    if idp_sso_url.present? && !::Security::InputSanitizer.valid_http_url?(idp_sso_url)
      errors.add(:idp_sso_url, "is an invalid entry")
    end
  end

  def sanitize_inputs
    self.idp_entity_id = ::Security::InputSanitizer.sanitize_text(idp_entity_id) if idp_entity_id.present?
    self.idp_sso_url = ::Security::InputSanitizer.sanitize_text(idp_sso_url) if idp_sso_url.present?
  end

  public
end
