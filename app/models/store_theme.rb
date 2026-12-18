# A store's storefront look, kept in stores.theme_config (jsonb): template, two brand colors and the
# home page hero text. Images (logo, hero) are attachments on Store.
class StoreTheme
  include ActiveModel::Model
  include ActiveModel::Attributes

  TEMPLATES = %w[classic bold minimal].freeze
  HEX = /\A#\h{6}\z/

  attribute :template, :string, default: "classic"
  attribute :accent_color, :string, default: "#E3FF8F" # buttons, chips, highlights
  attribute :brand_color, :string, default: "#5B5FEF"  # links and hover states
  attribute :hero_title_ar, :string
  attribute :hero_title_en, :string
  attribute :hero_subtitle_ar, :string
  attribute :hero_subtitle_en, :string

  validates :template, inclusion: { in: TEMPLATES }
  validates :accent_color, :brand_color, format: { with: HEX }

  def self.attribute_keys = attribute_names.map(&:to_sym)

  def initialize(config = {})
    super(config.to_h.symbolize_keys.slice(*self.class.attribute_keys))
  end

  def to_config = attributes.transform_values { |value| value.is_a?(String) ? value.strip.presence : value }.compact

  def hero_title(locale = I18n.locale) = localized(:hero_title, locale)
  def hero_subtitle(locale = I18n.locale) = localized(:hero_subtitle, locale)

  # Overrides the design tokens the storefront is styled with (see app/assets/tailwind/application.css).
  def css_variables
    {
      "--color-lime" => accent_color,
      "--color-lime-strong" => "color-mix(in oklab, #{accent_color} 88%, black)",
      "--color-lime-soft" => "color-mix(in oklab, #{accent_color} 30%, white)",
      "--color-lime-line" => "color-mix(in oklab, #{accent_color} 55%, white)",
      "--color-indigo" => brand_color
    }.map { |name, value| "#{name}: #{value};" }.join(" ")
  end

  private
    def localized(name, locale)
      ar, en = public_send(:"#{name}_ar").presence, public_send(:"#{name}_en").presence
      locale.to_sym == :en ? en || ar : ar || en
    end
end
