class GoogleMapsScraperService
  attr_reader :search, :driver, :results

  def initialize(search)
    @search = search
    @results = {
      companies: [],
      companies_count: 0,
      whatsapp_count: 0,
      phone_ids: []
    }
  end

  def perform
    setup_driver
    
    begin
      search_google_maps
      extract_results
      save_results
    rescue => e
      log_error(e)
      raise e
    ensure
      cleanup_driver
    end

    results
  end

  private

  def setup_driver
    options = Selenium::WebDriver::Chrome::Options.new
    options.add_argument('--headless')
    options.add_argument('--no-sandbox')
    options.add_argument('--disable-dev-shm-usage')
    options.add_argument('--disable-gpu')
    options.add_argument('--window-size=1920,1080')
    options.add_argument('user-agent=Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36')

    @driver = Selenium::WebDriver.for :chrome, options: options
    
    log_action('setup_driver', 'success')
  end

  def search_google_maps
    query = build_search_query
    url = "https://www.google.com/maps/search/#{URI.encode_www_form_component(query)}"
    
    driver.navigate.to url
    sleep 3 # Aguardar carregamento
    
    log_action('navigate_to_maps', 'success', { url: url })
  end

  def build_search_query
    parts = []
    parts << search.query if search.query.present?
    parts << search.location if search.location.present?
    parts.join(' ')
  end

  def extract_results
    # Scroll para carregar mais resultados
    scroll_results_panel
    
    # Extrair elementos de empresas
    business_elements = driver.find_elements(css: 'div[role="article"]')
    
    log_action('extract_business_elements', 'success', { count: business_elements.length })
    
    business_elements.each_with_index do |element, index|
      break if index >= 20 # Limitar a 20 resultados
      
      begin
        company_data = extract_company_data(element)
        results[:companies] << company_data if company_data
      rescue => e
        Rails.logger.error "Erro ao extrair empresa #{index}: #{e.message}"
      end
    end
  end

  def scroll_results_panel
    # Encontrar painel de resultados e fazer scroll
    begin
      results_panel = driver.find_element(css: 'div[role="feed"]')
      
      3.times do
        driver.execute_script('arguments[0].scrollTop = arguments[0].scrollHeight', results_panel)
        sleep 1
      end
    rescue => e
      Rails.logger.warn "Não foi possível fazer scroll: #{e.message}"
    end
  end

  def extract_company_data(element)
    data = {}
    
    # Nome
    begin
      name_element = element.find_element(css: 'div[class*="fontHeadlineSmall"]')
      data[:name] = name_element.text
    rescue
      return nil # Se não tem nome, não é válido
    end
    
    # Categoria
    begin
      category_element = element.find_element(css: 'div[class*="fontBodyMedium"] span')
      data[:category] = category_element.text
    rescue
      data[:category] = search.category
    end
    
    # Rating
    begin
      rating_element = element.find_element(css: 'span[role="img"]')
      rating_text = rating_element.get_attribute('aria-label')
      data[:rating] = extract_rating_from_text(rating_text)
    rescue
      data[:rating] = nil
    end
    
    # Clicar para ver detalhes
    element.click
    sleep 2
    
    # Extrair informações detalhadas
    extract_detailed_info(data)
    
    data
  end

  def extract_detailed_info(data)
    # Endereço
    begin
      address_button = driver.find_element(css: 'button[data-item-id*="address"]')
      data[:address] = address_button.get_attribute('aria-label')&.gsub('Endereço: ', '')
    rescue
      data[:address] = nil
    end
    
    # Telefone
    begin
      phone_button = driver.find_element(css: 'button[data-item-id*="phone"]')
      phone_text = phone_button.get_attribute('aria-label')&.gsub('Telefone: ', '')
      data[:phones] = extract_phones_from_text(phone_text) if phone_text
    rescue
      data[:phones] = []
    end
    
    # Website
    begin
      website_link = driver.find_element(css: 'a[data-item-id*="authority"]')
      data[:website] = website_link.get_attribute('href')
    rescue
      data[:website] = nil
    end
    
    # Horário (pode ser útil depois)
    # Reviews count
    begin
      reviews_element = driver.find_element(css: 'div[class*="fontBodyMedium"] span:nth-child(2)')
      reviews_text = reviews_element.text
      data[:reviews_count] = extract_reviews_count(reviews_text)
    rescue
      data[:reviews_count] = 0
    end
  end

  def extract_rating_from_text(text)
    return nil unless text
    match = text.match(/(\d+[,.]?\d*)/)
    match ? match[1].gsub(',', '.').to_f : nil
  end

  def extract_phones_from_text(text)
    return [] unless text
    
    # Regex para encontrar telefones brasileiros
    phones = text.scan(/\(?\d{2}\)?\s?\d{4,5}-?\d{4}/)
    phones.map { |p| p.gsub(/\D/, '') }
  end

  def extract_reviews_count(text)
    return 0 unless text
    match = text.match(/\((\d+)\)/)
    match ? match[1].to_i : 0
  end

  def save_results
    results[:companies].each do |company_data|
      save_company(company_data)
    end
    
    results[:companies_count] = results[:companies].length
  end

  def save_company(data)
    company = Company.find_or_initialize_by(name: data[:name], address: data[:address])
    
    company.assign_attributes(
      category: data[:category],
      rating: data[:rating],
      reviews_count: data[:reviews_count],
      website: data[:website],
      scraped_at: Time.current
    )
    
    # Extrair cidade e estado do endereço
    if data[:address].present?
      address_parts = data[:address].split(',').map(&:strip)
      company.city = address_parts[-2] if address_parts.length >= 2
      company.state = address_parts[-1] if address_parts.length >= 1
    end
    
    company.save!
    
    # Salvar telefones
    if data[:phones].present?
      data[:phones].each do |phone_number|
        phone = company.phones.find_or_create_by(raw_number: phone_number)
        results[:phone_ids] << phone.id
        
        # Verificar se é celular (números brasileiros com 9 dígitos)
        if phone_number.length == 11 && phone_number[2] == '9'
          phone.update(is_mobile: true)
          results[:whatsapp_count] += 1 if phone.is_mobile?
        end
      end
    end
    
    log_action('save_company', 'success', { company_id: company.id, name: company.name })
  end

  def cleanup_driver
    driver&.quit
  rescue => e
    Rails.logger.error "Erro ao fechar driver: #{e.message}"
  end

  def log_action(action, status, data = {})
    ScrapingLog.create(
      search: search,
      source: 'google_maps',
      action: action,
      status: status,
      response_data: data
    )
  end

  def log_error(error)
    ScrapingLog.create(
      search: search,
      source: 'google_maps',
      action: 'scraping',
      status: 'error',
      error_message: error.message,
      response_data: { backtrace: error.backtrace.first(5) }
    )
  end
end
