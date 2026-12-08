# Maps a row in the legacy Waypoint SQLite DB to its imported Rails record.
# Keyed uniquely on [source_table, source_id, target_type] so the import
# (db/seeds/waypoint_import.rb) is idempotent and FKs can be remapped on re-runs.
class WaypointImportMap < ApplicationRecord
  belongs_to :target, polymorphic: true, optional: true
end
