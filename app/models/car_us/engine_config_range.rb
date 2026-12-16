class CarUs::EngineConfigRange < ApplicationRecord
  # Year/displacement/cylinder ranges per engine code - powers VIN decode.
  validates :make, :model, :year_start, presence: true

  scope :for_engine_code, ->(code) { where(engine_code: code) }
end
