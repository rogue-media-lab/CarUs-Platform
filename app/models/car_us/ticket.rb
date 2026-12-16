class CarUs::Ticket < ApplicationRecord
  belongs_to :vehicle, class_name: "CarUs::Vehicle", optional: true

  validates :ticket_number, presence: true
end
