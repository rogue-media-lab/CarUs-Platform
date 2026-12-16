class CarUs::DtcEvent < ApplicationRecord
  belongs_to :vehicle, class_name: "CarUs::Vehicle", optional: true
  belongs_to :service_job, class_name: "CarUs::ServiceJob", optional: true

  validates :code, presence: true
end
