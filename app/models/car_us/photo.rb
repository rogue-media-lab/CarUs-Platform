class CarUs::Photo < ApplicationRecord
  # Raw import bookkeeping from the Waypoint agent. The image FILES still live on
  # the Thinkpad (~/.hermes/data/vehicle_photos) and must be copied over before
  # these rows are useful. reference_type/reference_id are remapped to Rails ids
  # where the source reference was resolvable; traceability to the source row is
  # kept in waypoint_import_maps.
  validates :photo_type, presence: true
end
