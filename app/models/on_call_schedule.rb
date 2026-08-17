class OnCallSchedule < ApplicationRecord
  include SoftDeletable
  validates :name, presence: true, length: { maximum: 100 }
  validates :time_zone, presence: true, length: { maximum: 50 }

  before_validation :sanitize_inputs

  private

  def sanitize_inputs
    self.name = ::Security::InputSanitizer.sanitize_text(name) if name.present?
    self.time_zone = ::Security::InputSanitizer.sanitize_text(time_zone) if time_zone.present?
  end

  public
end
