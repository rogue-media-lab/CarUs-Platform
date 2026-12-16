class CarUs::TransmissionAlias < ApplicationRecord
  # Code aliasing: OCR variants, rebadges, families -> one canonical code.
  RELATIONSHIPS = %w[ocr_variant rebadge family].freeze

  validates :alias_code, :canonical_code, :relationship, presence: true
  validates :alias_code, uniqueness: { scope: [:canonical_code, :relationship] }

  scope :canonical_for, ->(alias_code) { where(alias_code: alias_code) }
end
