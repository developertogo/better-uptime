# frozen_string_literal: true

module Settings
  class UpdateAccountService
    def self.call(user:, params:)
      user.update(params.slice(:first_name, :last_name, :time_zone, :phone_number))
    end
  end
end
