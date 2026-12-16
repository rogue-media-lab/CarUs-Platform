class CarUs::TransmissionSpec < ApplicationRecord
  # Per-platform transmission data: fluid type/qty, filter, pan torque.
  validates :year, :make, :model, :transmission, presence: true

  scope :by_application, -> { order(:make, :model, :year) }
end
