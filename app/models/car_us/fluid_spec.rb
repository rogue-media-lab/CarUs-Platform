class CarUs::FluidSpec < ApplicationRecord
  # OEM fluid spec keyed by transmission code - the heart of the spec library.
  validates :transmission_code, :oem_fluid_spec, presence: true

  scope :for_transmission, ->(code) { where(transmission_code: code) }
end
