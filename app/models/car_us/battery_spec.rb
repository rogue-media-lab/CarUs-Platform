class CarUs::BatterySpec < ApplicationRecord
  # Battery fitment: CCA, technology, AGM requirement per application.
  validates :make, :model, presence: true
end
