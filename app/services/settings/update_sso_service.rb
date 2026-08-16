# frozen_string_literal: true

module Settings
  class UpdateSsoService
    def self.call(team:, params:)
      sso = team.sso_configuration || team.build_sso_configuration
      sso.update(params)
    end
  end
end
