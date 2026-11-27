class Category < ApplicationRecord
  include AttachmentValidatable
  include AccentInsensitiveSearch

  # Categoría "automática": además de sus productos asignados, muestra todos
  # los productos con etiqueta "oferta" (sin sacarlos de su categoría real).
  # Se reconoce por el slug, que no cambia al renombrarla (solo se genera si
  # está vacío).
  DISCOUNT_SLUG = "descuentos".freeze

  has_many :products, -> { order(:position) }, dependent: :destroy
  has_one_attached :image

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true
  validates_attachment :image,
    content_types: %w[image/jpeg image/png image/webp image/gif],
    max_size: 8.megabytes

  before_validation :generate_slug, if: -> { slug.blank? && name.present? }

  default_scope { order(:position) }

  accent_insensitive_ransacker :name

  def self.ransackable_attributes(auth_object = nil)
    %w[name name_unaccent]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[products]
  end

  def discount?
    slug == DISCOUNT_SLUG
  end

  # Productos que se listan bajo esta categoría (cualquier estado).
  def listed_products
    scope = Product.where(category_id: id)
    discount? ? scope.or(Product.where(flag: :oferta)) : scope
  end

  # Usa la asociación precargada salvo en "Descuentos" (una query extra).
  def active_listed_products_count
    discount? ? listed_products.active.count : products.select(&:active?).size
  end

  def any_listed_products?
    discount? ? listed_products.exists? : products.any?
  end

  private

  def generate_slug
    self.slug = self.class.strip_accents(name).strip
                    .gsub(/[^a-z0-9\s-]/, "").gsub(/\s+/, "-")
  end
end
