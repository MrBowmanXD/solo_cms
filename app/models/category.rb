class Category < ApplicationRecord
  include Sluggable

  has_many :posts, dependent: :restrict_with_error

  normalizes :name, with: ->(name) { name.strip }

  validates :name, presence: true, uniqueness: { case_sensitive: false }

  scope :alphabetical, -> { order(:name) }

  def to_param
    slug
  end
end
