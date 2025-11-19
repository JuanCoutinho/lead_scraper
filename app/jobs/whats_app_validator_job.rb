class WhatsAppValidatorJob
  include Sidekiq::Job

  def perform(phone_id)
    phone = Phone.find(phone_id)
    return unless phone.is_mobile?

    validator = WhatsAppValidatorService.new(phone)
    validator.validate

    Rails.logger.info "WhatsApp validado para telefone ##{phone_id}: #{phone.number}"
  rescue => e
    Rails.logger.error "Erro ao validar WhatsApp do telefone ##{phone_id}: #{e.message}"
  end
end
