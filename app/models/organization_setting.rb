class OrganizationSetting < ApplicationRecord
  belongs_to :team

  validates :company_name, presence: true
end
