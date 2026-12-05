class Tag < ApplicationRecord
  include Sluggable

  has_many :post_tags, dependent: :destroy
  has_many :posts, through: :post_tags

  normalizes :name, with: ->(name) { name.strip }

  validates :name, presence: true, uniqueness: { case_sensitive: false }

  scope :alphabetical, -> { order(:name) }

  def to_param
    slug
  end
end
