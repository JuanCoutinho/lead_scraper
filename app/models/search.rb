class Search < ApplicationRecord
  has_many :scraping_logs, dependent: :destroy

  # O HASH que está funcionando
  STATUSES = {
    pending: 0,
    processing: 1,
    completed: 2,
    failed: 3
  }

  scope :recent, -> { order(created_at: :desc) }

  validates :query, presence: true
  validates :location, presence: true

  # --- ADICIONE ESSES MÉTODOS A PARTIR DAQUI ---

  # 1. Substitui o 'search.status.humanize' que quebrou
  # (Converte o número '2' para o texto "Completed", '1' para "Processing", etc.)
  def status_text
    # .invert troca o HASH para { 0 => :pending, 1 => :processing, ... }
    # Se 'status' for nil, ele usa :pending por padrão (como no seu erro)
    (STATUSES.invert[status] || :pending).to_s.humanize
  end

  # 2. Recria os métodos '?' que a view precisa
  def completed?
    status == STATUSES[:completed] # Checa se o número do status == 2
  end

  def processing?
    status == STATUSES[:processing] # Checa se o número do status == 1
  end

  def failed?
    status == STATUSES[:failed] # Checa se o número do status == 3
  end

  def pending?
    # Checa se o status é 0 ou se está nulo (como no seu erro)
    status == STATUSES[:pending] || status.nil?
  end
end