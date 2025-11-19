class Category < ApplicationRecord
  has_many :companies

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true

  before_validation :generate_slug

  scope :popular, -> { where('companies_count > 0').order(companies_count: :desc) }
  scope :alphabetical, -> { order(name: :asc) }

  private

  def generate_slug
    self.slug = name.parameterize if name.present? && slug.blank?
  end
end
