class CarUs::FluidApplication < ApplicationRecord
  # Make/model/years -> OEM fluid spec application matrix.
  validates :make, :model, :oem_fluid_spec, :source_vendor, presence: true

  scope :by_make, ->(make) { where(make: make) }
end
