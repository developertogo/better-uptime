# frozen_string_literal: true

require "rswag/ui"

Rswag::Ui.configure do |c|
  c.openapi_endpoint "/swagger/v1/swagger.yaml", "BetterUptime API V1"
end
