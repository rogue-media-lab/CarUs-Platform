class CarUs::JobTimeEntry < ApplicationRecord
  belongs_to :service_job, class_name: "CarUs::ServiceJob"

  # The tech's actual clock time per task - feeds book-vs-actual reporting.
end
