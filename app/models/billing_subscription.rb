class BillingSubscription < ApplicationRecord
  belongs_to :team

  validates :plan_name, inclusion: { in: %w[Free Pro Enterprise] }
  validates :status, inclusion: { in: %w[active trialing past_due canceled] }
end
