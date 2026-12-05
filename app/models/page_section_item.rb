class PageSectionItem < ApplicationRecord
  belongs_to :section,
    class_name: "PageSection",
    foreign_key: :page_section_id,
    inverse_of: :items

  has_one_attached :image

  validates :title, presence: true, if: -> { section&.services? || section&.testimonials? }

  scope :ordered, -> { order(:position, :id) }

  before_create :assign_position, if: -> { position.blank? || position.zero? }

  private

  def assign_position
    self.position = (section.items.maximum(:position) || -1) + 1
  end
end
