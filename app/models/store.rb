class Store < ApplicationRecord
  TRIAL_LENGTH = 14.days
  RESERVED_SUBDOMAINS = %w[
    admin api app assets blog cdn dev docs fina ftp help mail shop staging static status support test www
  ].freeze
  NATIONAL_ADDRESS_FIELDS = %i[region city district street building_number postal_code].freeze

  has_many :users, dependent: :destroy
  has_many :categories, dependent: :delete_all
  has_many :products, dependent: :destroy
  # Orders and quote requests first: customers can't be deleted while they still have them.
  has_many :orders, dependent: :destroy
  has_many :quote_requests, dependent: :destroy
  has_many :customers, dependent: :destroy
  has_many :phone_otps, dependent: :delete_all
  has_many :whatsapp_messages, dependent: :delete_all
  has_many :payment_transactions, dependent: :delete_all
  has_many :page_visits, dependent: :delete_all
  has_many :catalog_imports, dependent: :destroy
  has_many :pos_sync_events, dependent: :delete_all
  has_one :subscription, class_name: "StoreSubscription", dependent: :destroy

  has_secure_token :pos_secret

  has_one_attached :logo
  has_one_attached :hero_image

  enum :subscription_status, %w[trialing active past_due canceled].index_by(&:itself), validate: true

  normalizes :whatsapp_phone_number_id, with: ->(value) { value.strip.presence }
  normalizes :iban, with: ->(value) { value.gsub(/\s/, "").upcase.presence }
  normalizes :bank_name, :bank_account_name, with: ->(value) { value.squish.presence }
  normalizes :subdomain, with: ->(value) { value.strip.downcase.presence }
  # Accepts what merchants paste: "https://Shop.Example.com/" -> "shop.example.com".
  normalizes :custom_domain, with: ->(value) { value.strip.downcase.sub(%r{\Ahttps?://}, "").sub(%r{[/?#].*\z}, "").delete_suffix(".").presence }
  normalizes :email, with: ->(value) { value.strip.downcase.presence }
  normalizes :phone, :whatsapp_phone, with: ->(value) { PhoneNumber.normalize(value) }
  normalizes :website, with: ->(value) { normalize_website(value) }
  normalizes :country_code, with: ->(value) { value.strip.upcase }
  normalizes :name_ar, :name_en, :region, :city, :district, :street, with: ->(value) { value.squish.presence }
  normalizes :building_number, :postal_code, :unified_number_700, :cr_number, :vat_number,
    with: ->(value) { value.gsub(/\s/, "").presence }

  validates :name_ar, presence: true
  validates :subdomain, presence: true, uniqueness: true,
    format: { with: /\A[a-z0-9](?:[a-z0-9-]{1,30})[a-z0-9]\z/ },
    exclusion: { in: RESERVED_SUBDOMAINS }
  validates :whatsapp_phone_number_id, uniqueness: true, format: { with: /\A\d+\z/ }, allow_nil: true
  validates :iban, format: { with: /\ASA\d{22}\z/ }, allow_nil: true
  validates :iban, :bank_name, :bank_account_name, presence: true, if: :accept_bank_transfer?
  validates :custom_domain, uniqueness: true, allow_nil: true,
    format: { with: /\A(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+[a-z]{2,}\z/ }
  validate :custom_domain_not_fina_shop

  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_nil: true
  validates :phone, :whatsapp_phone, format: { with: PhoneNumber::E164 }, allow_nil: true
  validates :website, format: { with: %r{\Ahttps?://[^\s/]+\.[^\s]+\z} }, allow_nil: true
  validates :country_code, format: { with: /\A[A-Z]{2}\z/ }

  with_options if: :saudi? do
    validates :building_number, format: { with: /\A\d{4}\z/ }, allow_nil: true
    validates :postal_code, format: { with: /\A\d{5}\z/ }, allow_nil: true
  end

  validates :vat_number, format: { with: /\A3\d{13}3\z/ }, allow_nil: true
  validates :cr_number, format: { with: /\A\d{10}\z/ }, allow_nil: true
  validates :unified_number_700, format: { with: /\A7\d{9}\z/ }, allow_nil: true

  validate :zatca_requires_identity, if: :zatca_enabled?
  validate { theme.tap(&:validate).errors.each { |error| errors.add(:"theme_#{error.attribute}", error.type) } }
  validate :theme_images_are_valid
  validate :features_in_plan

  before_validation :start_trial, on: :create

  # Finds the store served on a storefront host: <subdomain>.<root domain> or a custom domain.
  def self.find_by_host(host)
    host = host.to_s.downcase
    if (subdomain = Hosts.subdomain_of(host))
      find_by(subdomain: subdomain)
    else
      find_by(custom_domain: host)
    end
  end

  def self.normalize_website(value)
    value = value.strip
    return if value.blank?

    value.match?(%r{\Ahttps?://}i) ? value : "https://#{value}"
  end

  def theme = StoreTheme.new(theme_config)

  def plan = Plan.for(self)
  def trial_expired? = trialing? && trial_ends_at.present? && trial_ends_at.past?

  # Offline payment methods this store offers this buyer.
  def offline_methods_for(customer)
    [ ("bank_transfer" if accept_bank_transfer?), ("cod" if accept_cod?), ("net_terms" if customer&.net_terms_days) ].compact
  end

  def theme=(attributes)
    self.theme_config = StoreTheme.new(theme_config.merge(attributes.to_h.stringify_keys)).to_config
  end

  def name(locale = I18n.locale)
    (locale.to_sym == :en && name_en.presence) || name_ar
  end

  def description(locale = I18n.locale)
    locale.to_sym == :en ? description_en.presence || description_ar : description_ar.presence || description_en
  end

  def saudi?
    country_code == "SA"
  end

  def onboarded? = onboarding_completed_at.present?

  def national_address_complete?
    NATIONAL_ADDRESS_FIELDS.all? { |field| self[field].present? }
  end

  private
    def start_trial
      self.trial_ends_at ||= TRIAL_LENGTH.from_now if trialing?
    end

    # ZATCA e-invoicing needs the VAT number and the full national address (FinaShop's rule too).
    def zatca_requires_identity
      errors.add(:zatca_enabled, :requires_identity) unless vat_number.present? && national_address_complete?
    end

    def custom_domain_not_fina_shop
      if custom_domain&.then { |domain| domain == "fina.shop" || domain.end_with?(".fina.shop") }
        errors.add(:custom_domain, :exclusion)
      end
    end

    def theme_images_are_valid
      { logo: logo, hero_image: hero_image }.each do |name, image|
        next unless image.attached?
        errors.add(name, :invalid_type) unless image.content_type.in?(Product::IMAGE_TYPES)
        errors.add(name, :too_large) if image.byte_size > Product::MAX_IMAGE_SIZE
      end
    end

    def features_in_plan
      return if new_record?

      policy = PlanPolicy.new(self)
      errors.add(:custom_domain, :plan_limit) if custom_domain_changed? && custom_domain.present? && !policy.custom_domain?
      errors.add(:pos_sync_enabled, :plan_limit) if pos_sync_enabled_changed? && pos_sync_enabled? && !policy.pos_sync?
    end
end
