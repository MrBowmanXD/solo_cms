class PageSection < ApplicationRecord
  KINDS = {
    "hero" => "Portada (hero)",
    "rich_text" => "Texto",
    "image_text" => "Imagen + texto",
    "services" => "Servicios",
    "gallery" => "Galería",
    "testimonials" => "Testimonios",
    "cta" => "Llamada a la acción",
    "contact" => "Contacto"
  }.freeze

  belongs_to :page

  has_rich_text :body
  has_one_attached :image

  has_many :items,
    -> { order(:position, :id) },
    class_name: "PageSectionItem",
    foreign_key: :page_section_id,
    dependent: :destroy,
    inverse_of: :section

  accepts_nested_attributes_for :items,
    allow_destroy: true,
    reject_if: ->(attributes) {
      attributes["id"].blank? && attributes["image"].blank? &&
        attributes.values_at("title", "subtitle", "body", "icon").all?(&:blank?)
    }

  enum :kind, KINDS.keys.index_with(&:itself), default: :rich_text, validate: true

  validates :title, presence: true, unless: :gallery?

  scope :ordered, -> { order(:position, :id) }

  before_create :assign_position, if: -> { position.blank? || position.zero? }

  def kind_label
    KINDS.fetch(kind, kind.to_s.humanize)
  end

  private

  def assign_position
    self.position = (page.sections.maximum(:position) || -1) + 1
  end
end
