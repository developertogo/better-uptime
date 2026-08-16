class OnCallSchedule < ApplicationRecord
  include SoftDeletable
  validates :name, presence: true
  validates :time_zone, presence: true
end
