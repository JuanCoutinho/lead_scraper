class ScrapingLog < ApplicationRecord
  belongs_to :search

  validates :source, presence: true
  validates :action, presence: true

  scope :recent, -> { order(created_at: :desc) }
  scope :errors, -> { where(status: 'error') }
  scope :successful, -> { where(status: 'success') }

  def success?
    status == 'success'
  end

  def error?
    status == 'error'
  end
end
