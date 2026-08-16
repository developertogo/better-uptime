# frozen_string_literal: true

module Settings
  class UpdateOrganizationService
    def self.call(team:, params:)
      setting = team.organization_setting || team.build_organization_setting
      setting.update(params)
    end
  end
end
