# frozen_string_literal: true

class StatusPage < ApplicationRecord
  include SoftDeletable
  has_many :status_page_components, -> { order(position: :asc) }, dependent: :destroy

  validates :name, presence: true
  validates :subdomain, presence: true, uniqueness: true
end
