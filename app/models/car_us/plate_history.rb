class CarUs::PlateHistory < ApplicationRecord
  belongs_to :vehicle, class_name: "CarUs::Vehicle", optional: true

  # Plate observations over time - the lookup history behind plate -> vehicle.
end
