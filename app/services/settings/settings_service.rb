# frozen_string_literal: true

module Settings
  class SettingsService
  end

  class UpdateAccountService
    def self.call(user:, params:)
      user.update(params.slice(:first_name, :last_name, :time_zone, :phone_number))
    end
  end

  class UpdateSecurityService
    def self.call(user:, params:)
      if params[:totp_enabled] == "1" || params[:totp_enabled] == true
        user.enable_totp!
      elsif params[:totp_enabled] == "0" || params[:totp_enabled] == false
        user.disable_totp!
      end

      if params[:password].present?
        user.update(password: params[:password], password_confirmation: params[:password_confirmation])
      else
        true
      end
    end
  end

  class UpdateOrganizationService
    def self.call(team:, params:)
      setting = team.organization_setting || team.build_organization_setting
      setting.update(params)
    end
  end

  class UpdateSsoService
    def self.call(team:, params:)
      sso = team.sso_configuration || team.build_sso_configuration
      sso.update(params)
    end
  end

  class CreateApiKeyService
    def self.call(team:, name:)
      ApiKey.generate_for(team, name: name)
    end
  end
end
