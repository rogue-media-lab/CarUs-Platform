class CarUs::DtcCode < ApplicationRecord
  # Diagnostic trouble codes - small now, strategic feature later.
  validates :code, presence: true

  scope :for_code, ->(code) { where(code: code) }
end
