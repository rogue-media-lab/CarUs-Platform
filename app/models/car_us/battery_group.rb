class CarUs::BatteryGroup < ApplicationRecord
  # BCI group dimensions/terminal layout/hold-down per group code.
  validates :group_code, presence: true
end
