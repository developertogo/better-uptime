# frozen_string_literal: true

module Settings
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
end
