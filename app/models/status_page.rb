# frozen_string_literal: true

class StatusPage < ApplicationRecord
  include SoftDeletable
  has_many :status_page_components, -> { order(position: :asc) }, dependent: :destroy

  validates :name, presence: true, length: { maximum: 100 }
  validates :subdomain, presence: true, uniqueness: true, length: { maximum: 63 }, format: { with: /\A[a-z0-9-]+\z/, message: "only allows lowercase alphanumeric and hyphens" }
  validates :headline, length: { maximum: 120 }

  before_validation :sanitize_inputs

  private

  def sanitize_inputs
    self.name = ::Security::InputSanitizer.sanitize_text(name) if name.present?
    self.headline = ::Security::InputSanitizer.sanitize_text(headline) if headline.present?
    self.subdomain = subdomain.to_s.downcase.strip if subdomain.present?
  end

  public
end
