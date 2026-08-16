class SsoConfiguration < ApplicationRecord
  belongs_to :team

  validates :provider, inclusion: { in: %w[saml oidc google okta] }
end
