module Sluggable
  extend ActiveSupport::Concern

  included do
    before_validation :generate_slug
    validates :slug, presence: true, uniqueness: true
  end

  private

  # Derives a URL-friendly slug from +title+ (or +name+) when one is not
  # supplied explicitly. Explicit slugs set in the admin are left untouched.
  def generate_slug
    return if slug.present?

    source = respond_to?(:title) ? title : name
    self.slug = source.to_s.parameterize if source.present?
  end
end
