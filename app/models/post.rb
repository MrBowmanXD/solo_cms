class Post < ApplicationRecord
  include Sluggable

  belongs_to :user
  belongs_to :category

  has_rich_text :body

  has_many :post_tags, dependent: :destroy
  has_many :tags, through: :post_tags

  normalizes :title, with: ->(title) { title.strip }
  normalizes :excerpt, with: ->(excerpt) { excerpt.strip }

  validates :title, presence: true

  scope :published, -> { where(published_at: ..Time.current).order(published_at: :desc) }
  scope :drafts, -> { where(published_at: nil) }
  scope :recent, -> { order(created_at: :desc) }

  def published?
    published_at.present? && published_at <= Time.current
  end

  def draft?
    !published?
  end

  def reading_time
    words = body.to_plain_text.split.size
    [ (words / 200.0).ceil, 1 ].max
  end

  def to_param
    slug
  end
end
