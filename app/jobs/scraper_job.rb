class ScraperJob
  include Sidekiq::Job

  def perform(search_id)
    search = Search.find(search_id)
    search.update(status: :processing, started_at: Time.current)

    begin
      service = GoogleMapsScraperService.new(search)
      results = service.perform

      search.update(
        status: :completed,
        completed_at: Time.current,
        total_results: results[:companies_count],
        companies_found: results[:companies_count],
        whatsapp_found: results[:whatsapp_count]
      )

      # Enfileirar validação de WhatsApp para telefones móveis
      results[:phone_ids].each do |phone_id|
        WhatsAppValidatorJob.perform_async(phone_id)
      end

      Rails.logger.info "Scraping concluído para busca ##{search_id}: #{results[:companies_count]} empresas encontradas"
    rescue => e
      search.update(
        status: :failed,
        completed_at: Time.current,
        error_message: e.message
      )

      Rails.logger.error "Erro no scraping da busca ##{search_id}: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      
      raise e
    end
  end
end
