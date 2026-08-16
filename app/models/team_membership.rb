class TeamMembership < ApplicationRecord
  include SoftDeletable
  belongs_to :team
  belongs_to :user

  validates :role, inclusion: { in: %w[owner admin member viewer] }
  validates :user_id, uniqueness: { scope: :team_id }
end
