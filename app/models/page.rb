class Page < ApplicationRecord
  include Sluggable

  has_rich_text :body

  has_many :sections, -> { order(:position, :id) }, class_name: "PageSection", dependent: :destroy

  normalizes :title, with: ->(title) { title.strip }

  validates :title, presence: true

  scope :published, -> { where(published_at: ..Time.current) }
  scope :drafts, -> { where(published_at: nil) }
  scope :navigation, -> { where(show_in_navigation: true).order(:nav_order, :title) }

  def published?
    published_at.present? && published_at <= Time.current
  end

  def draft?
    !published?
  end

  def to_param
    slug
  end
end
