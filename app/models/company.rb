class Company < ApplicationRecord
  has_many :phones, dependent: :destroy

  validates :name, presence: true
  validates :google_place_id, uniqueness: true, allow_nil: true

  geocoded_by :address
  after_validation :geocode, if: ->(obj) { obj.address.present? && obj.address_changed? }

  scope :with_whatsapp, -> { joins(:phones).where(phones: { is_whatsapp: true }).distinct }
  scope :by_category, ->(category) { where(category: category) }
  scope :by_city, ->(city) { where(city: city) }
  scope :by_state, ->(state) { where(state: state) }
  scope :recent, -> { order(created_at: :desc) }
  scope :top_rated, -> { where.not(rating: nil).order(rating: :desc) }

  # --- CORREÇÃO DO RANSACK ADICIONADA AQUI ---

  # 1. Permite que Ransack pesquise os atributos (colunas)
  # (Este código veio da sua mensagem de erro anterior)
  def self.ransackable_attributes(auth_object = nil)
    ["address", "category", "city", "country", "created_at", "email",
     "google_place_id", "id", "latitude", "longitude", "name",
     "postal_code", "rating", "reviews_count", "scraped_at", "state",
     "updated_at", "website"]
  end

  # 2. Permite que Ransack pesquise através de associações
  # (O controller usa 'includes(:phones)', então isso é necessário)
  def self.ransackable_associations(auth_object = nil)
    ["phones"]
  end

  # --- FIM DA CORREÇÃO ---

  def has_whatsapp?
    phones.where(is_whatsapp: true).exists?
  end

  def primary_phone
    phones.where(is_whatsapp: true).first || phones.first
  end

  def whatsapp_phones
    phones.where(is_whatsapp: true)
  end

  def mobile_phones
    phones.where(is_mobile: true)
  end

  def formatted_address
    [address, city, state, postal_code].compact.join(", ")
  end

  def rating_stars
    return 0 if rating.nil?
    rating.round(1)
  end

  def whatsapp_link
    return nil unless has_whatsapp?
    phone = primary_phone
    return nil unless phone

    # Remove caracteres não numéricos
    clean_number = phone.number.gsub(/\D/, '')
    "https://wa.me/#{clean_number}"
  end
end