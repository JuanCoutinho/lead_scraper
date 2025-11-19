class PhoneExtractorService
  attr_reader :text, :country

  def initialize(text, country = :BR)
    @text = text
    @country = country
  end

  def extract
    return [] if text.blank?

    phones = []
    
    # Regex para telefones brasileiros
    # Formatos: (11) 98888-8888, 11 98888-8888, 1198888888, +55 11 98888-8888
    brazilian_patterns = [
      /\+?55\s?\(?(\d{2})\)?\s?(\d{4,5})-?(\d{4})/,  # +55 (11) 98888-8888
      /\(?(\d{2})\)?\s?(\d{4,5})-?(\d{4})/,          # (11) 98888-8888
      /(\d{2})(\d{4,5})(\d{4})/                       # 11988888888
    ]

    brazilian_patterns.each do |pattern|
      matches = text.scan(pattern)
      matches.each do |match|
        phone = normalize_phone(match.join)
        phones << phone if phone && valid_phone?(phone)
      end
    end

    phones.uniq
  end

  def normalize_phone(phone_string)
    return nil if phone_string.blank?

    # Remove todos os caracteres não numéricos
    clean = phone_string.gsub(/\D/, '')

    # Se começar com 55 (código do Brasil), remove
    clean = clean[2..-1] if clean.start_with?('55') && clean.length > 11

    # Telefone brasileiro deve ter 10 ou 11 dígitos
    return nil unless [10, 11].include?(clean.length)

    # Formata no padrão E.164
    "+55#{clean}"
  end

  def valid_phone?(phone)
    return false if phone.blank?

    parsed = Phonelib.parse(phone)
    parsed.valid?
  end

  def extract_and_classify
    phones = extract

    phones.map do |phone|
      parsed = Phonelib.parse(phone)
      
      {
        number: phone,
        formatted: parsed.international,
        country_code: parsed.country,
        is_mobile: parsed.type == :mobile,
        is_valid: parsed.valid?,
        type: parsed.type
      }
    end
  end
end
