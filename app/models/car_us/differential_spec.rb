class CarUs::DifferentialSpec < ApplicationRecord
  # Axle code/size/position -> fluid weight, friction modifier, capacities.
  validates :make, :model, presence: true

  scope :for_axle_code, ->(code) { where(axle_code: code) }
end
