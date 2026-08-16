# frozen_string_literal: true

module Settings
  class CreateApiKeyService
    def self.call(team:, name:)
      ApiKey.generate_for(team, name: name)
    end
  end
end
