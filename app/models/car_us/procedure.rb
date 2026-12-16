class CarUs::Procedure < ApplicationRecord
  belongs_to :service_job, class_name: "CarUs::ServiceJob"

  DIFFICULTIES = %w[easy medium hard nightmare].freeze

  validates :step_number, numericality: { only_integer: true }, allow_nil: true
end
