class Phone < ApplicationRecord
  belongs_to :company

  # --- BYPASS DO ERRO DO ENUM ---
  # Removemos o 'enum' e colocamos um HASH
  PHONE_TYPES = {
    unknown: 0,
    mobile: 1,
    landline: 2
  }
  # --- FIM DO BYPASS ---

  validates :number, presence: true
  validates :number, uniqueness: { scope: :company_id }

  before_validation :normalize_phone
  after_create :check_if_mobile

  scope :mobile_numbers, -> { where(is_mobile: true) }
  scope :whatsapp_numbers, -> { where(is_whatsapp: true) }
  scope :verified, -> { where.not(whatsapp_verified_at: nil) }

  def formatted_number
    return number if number.blank?

    parsed = Phonelib.parse(number)
    parsed.valid? ? parsed.international : number
  end

  def brazilian?
    country_code == '55' || country_code == 'BR'
  end

  # --- MÉTODOS MANUAIS PARA O BYPASS ---
  # (Isso recria os métodos 'mobile?', 'landline?', etc.)

  def phone_type
    # .invert vira { 0 => :unknown, 1 => :mobile, ... }
    # E lê o valor do banco de dados
    PHONE_TYPES.invert[read_attribute(:phone_type)] || :unknown
  end

  def mobile?
    phone_type == :mobile
  end

  def landline?
    phone_type == :landline
  end

  def unknown?
    phone_type == :unknown
  end
  # --- FIM DOS MÉTODOS MANUAIS ---

  private

  def normalize_phone
    # 'raw_number' estava no seu código original. Se 'number' for o
    # campo correto, troque 'raw_number' por 'number' aqui.
    # Vou manter como estava no seu código:
    return if raw_number.blank?

    parsed = Phonelib.parse(raw_number, :BR)

    if parsed.valid?
      self.number = parsed.e164
      self.country_code = parsed.country
    else
      # Tenta limpar e formatar manualmente
      clean = raw_number.gsub(/\D/, '')
      self.number = clean
    end
  end

  def check_if_mobile
    return if number.blank?

    parsed = Phonelib.parse(number)

    if parsed.valid?
      # Aqui nós usamos o HASH em vez do enum
      phone_type_value = parsed.type == :mobile ? PHONE_TYPES[:mobile] : PHONE_TYPES[:landline]

      self.update_columns(
        is_mobile: parsed.type == :mobile,
        phone_type: phone_type_value
      )
    end
  end
end