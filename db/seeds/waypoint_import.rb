# Waypoint SQLite -> CarUs-Platform import (Tier 1 + Tier 2, see ~/rogue/waypoint-agent/IMPORT_ANALYSIS.md)
#
# Idempotent: every source row is tracked in waypoint_import_maps (sqlite id -> Rails id),
# so re-runs update nothing and duplicate nothing. Source timestamps are preserved.
#
# Run:
#   WAYPOINT_DB=~/rogue/waypoint-agent/vehicle_data.db bin/rails runner db/seeds/waypoint_import.rb
#
# The DB file contains customer PII — it must never be committed to this repo.

require "sqlite3"

db_path = ENV["WAYPOINT_DB"] || File.expand_path("~/rogue/waypoint-agent/vehicle_data.db")
raise "Waypoint DB not found at #{db_path}" unless File.exist?(db_path)

sqlite = SQLite3::Database.new(db_path)
sqlite.results_as_hash = true

def ts(value)
  return nil if value.nil? || value.to_s.strip.empty?
  Time.zone.parse(value.to_s)
end

def map_for(source_table, source_id, target_type)
  WaypointImportMap.find_by(source_table: source_table, source_id: source_id, target_type: target_type)
end

def map!(source_table, source_id, target_type, target_id)
  WaypointImportMap.find_or_create_by!(
    source_table: source_table, source_id: source_id, target_type: target_type, target_id: target_id
  )
end

counts = Hash.new(0)

ActiveRecord::Base.transaction do
  # ── Home for imported jobs: a Waypoint Import shop + technician ──────────
  import_shop = CarUs::Shop.find_or_create_by!(slug: "waypoint-import") do |s|
    s.name = "Waypoint (imported)"
    s.description = "Bookkeeping home for records imported from the Waypoint agent"
    s.active = false
  end
  import_tech = Technician.find_or_create_by!(email: "waypoint@import.local") do |t|
    t.shop = import_shop
    t.password = SecureRandom.hex(16)
    t.role = :tech
  end

  # ── customers -> car_owners ───────────────────────────────────────────────
  sqlite.execute("SELECT * FROM customers ORDER BY id").each do |row|
    next if map_for("customers", row["id"], "CarOwner")
    name_parts = row["name"].to_s.split(" ", 2)
    owner = CarOwner.create!(
      email: row["email"].present? ? row["email"] : "waypoint-customer-#{row['id']}@import.local",
      first_name: name_parts[0].presence,
      last_name: name_parts[1].presence,
      phone: row["phone"],
      notes: row["notes"],
      password: SecureRandom.hex(16)
    )
    owner.update_columns(created_at: ts(row["created_at"]) || Time.current, updated_at: ts(row["updated_at"]) || Time.current)
    map!("customers", row["id"], "CarOwner", owner.id)
    counts[:car_owners] += 1
  end

  # ── labor_times -> car_us_labor_times (Tier 1, direct) ────────────────────
  sqlite.execute("SELECT * FROM labor_times ORDER BY id").each do |row|
    next if map_for("labor_times", row["id"], "CarUs::LaborTime")
    lt = CarUs::LaborTime.create!(
      service: row["service"], category: row["category"], hours: row["hours"], notes: row["notes"],
      make: row["make"], model: row["model"], year_start: row["year_start"], year_end: row["year_end"],
      generation: row["generation"]
    )
    lt.update_columns(created_at: ts(row["created_at"]) || Time.current, updated_at: ts(row["updated_at"]) || Time.current)
    map!("labor_times", row["id"], "CarUs::LaborTime", lt.id)
    counts[:labor_times] += 1
  end

  # ── vehicles -> car_us_vehicles ───────────────────────────────────────────
  sqlite.execute("SELECT * FROM vehicles ORDER BY id").each do |row|
    next if map_for("vehicles", row["id"], "CarUs::Vehicle")
    owner_map = row["customer_id"] && map_for("customers", row["customer_id"], "CarOwner")
    vehicle = CarUs::Vehicle.create!(
      car_owner_id: owner_map&.target_id,
      vin: row["vin"].presence, year: row["year"], make: row["make"], model: row["model"],
      trim: row["trim"], engine_size: row["engine_size"], transmission: row["transmission"],
      mileage: row["mileage_in"], notes: row["notes"],
      engine_code: row["engine_code"], engine_vin_digit: row["engine_vin_digit"],
      engine_code_candidates: row["engine_code_candidates"], engine_code_status: row["engine_code_status"],
      engine_displacement: row["engine_displacement"], engine_cylinders: row["engine_cylinders"],
      engine_identity: row["engine_identity"], engine_split: row["engine_split"],
      engine_split_detail: row["engine_split_detail"], needs_reverify: row["needs_reverify"],
      drive_type: row["drive_type"], body_class: row["body_class"],
      plate: row["plate"], plate_state: row["plate_state"], generation: row["generation"]
    )
    vehicle.update_columns(created_at: ts(row["created_at"]) || Time.current, updated_at: ts(row["updated_at"]) || Time.current)
    map!("vehicles", row["id"], "CarUs::Vehicle", vehicle.id)
    counts[:vehicles] += 1
  end

  # ── jobs -> car_us_service_jobs (+ derived car_us_service_records) ────────
  sqlite.execute("SELECT * FROM jobs ORDER BY id").each do |row|
    vmap = map_for("vehicles", row["vehicle_id"], "CarUs::Vehicle")
    next if map_for("jobs", row["id"], "CarUs::ServiceJob")

    status = case row["status"].to_s
             when "complete" then "completed"
             when "completed" then "completed"
             else "open"
             end
    job = CarUs::ServiceJob.create!(
      vehicle_id: vmap&.target_id,
      technician_id: import_tech.id,
      description: row["description"].presence || "(no description)",
      book_hours: row["booked_minutes"] ? (row["booked_minutes"] / 60.0).round(2) : nil,
      status: status,
      notes: row["notes"],
      completed_at: status == "completed" ? ts(row["end_date"]) : nil,
      job_number: row["job_number"], short_desc: row["short_desc"],
      start_date: ts(row["start_date"]), end_date: ts(row["end_date"]),
      priority: row["priority"].presence, mileage_at_service: row["mileage_at_service"],
      time_in_minutes: row["time_in_minutes"],
      total_parts_cost: row["total_parts_cost"], total_labor_cost: row["total_labor_cost"],
      payment_status: row["payment_status"].presence, paid_on: row["paid_on"].presence&.to_date,
      labor_type: row["labor_type"].presence
    )
    job.update_columns(created_at: ts(row["created_at"]) || Time.current, updated_at: ts(row["updated_at"]) || Time.current)
    map!("jobs", row["id"], "CarUs::ServiceJob", job.id)
    counts[:service_jobs] += 1

    # Derive an owner-visible service record for every completed job
    next if map_for("jobs", row["id"], "CarUs::ServiceRecord") || status != "completed"
    record = CarUs::ServiceRecord.create!(
      vehicle_id: vmap&.target_id,
      service_date: (ts(row["end_date"]) || ts(row["start_date"]) || ts(row["created_at"])).to_date,
      mileage: row["mileage_at_service"],
      description: row["short_desc"].presence || row["description"],
      technician_name: "Waypoint",
      cost: [ row["total_parts_cost"], row["total_labor_cost"] ].compact.sum
    )
    record.update_columns(created_at: ts(row["created_at"]) || Time.current, updated_at: ts(row["updated_at"]) || Time.current)
    map!("jobs", row["id"], "CarUs::ServiceRecord", record.id)
    counts[:service_records] += 1
  end

  # ── job_parts -> car_us_job_parts (soft-deleted rows carried, not dropped) ─
  sqlite.execute("SELECT * FROM job_parts ORDER BY id").each do |row|
    jmap = map_for("jobs", row["job_id"], "CarUs::ServiceJob")
    next if map_for("job_parts", row["id"], "CarUs::JobPart")
    part = CarUs::JobPart.create!(
      service_job_id: jmap&.target_id,
      name: row["part_name"].presence || "(part)",
      quantity: row["quantity"] || 1,
      cost: row["unit_cost"],
      part_number: row["part_number"].presence, oem_number: row["oem_number"].presence,
      supplier: row["supplier"].presence, notes: row["notes"],
      deleted_at: ts(row["deleted_at"])
    )
    part.update_columns(created_at: ts(row["created_at"]) || Time.current, updated_at: ts(row["created_at"]) || Time.current)
    map!("job_parts", row["id"], "CarUs::JobPart", part.id)
    counts[:job_parts] += 1
  end

  # ── filter_crossref -> car_us_part_cross_references ───────────────────────
  # crosses_to is a JSON map of equivalent brand numbers (not a single OEM).
  # Extract the OEM numbers it lists; rows without one get a per-row placeholder
  # (the table has a unique index on [oem_number, brand], and several source
  # rows share a brand with no OEM listed).
  sqlite.execute("SELECT * FROM filter_crossref ORDER BY id").each do |row|
    next if map_for("filter_crossref", row["id"], "CarUs::PartCrossReference")
    crosses = begin
      row["crosses_to"].present? ? JSON.parse(row["crosses_to"]) : nil
    rescue JSON::ParserError
      nil
    end
    oem = if crosses.is_a?(Hash) && crosses.any? { |k, _| k.to_s.end_with?("OEM") }
      crosses.select { |k, _| k.to_s.end_with?("OEM") }.values.join(", ")
    else
      "n/a:#{row['part_number']}"
    end
    xref = CarUs::PartCrossReference.create!(
      oem_number: oem,
      brand: row["brand"].presence, brand_number: row["part_number"].presence,
      part_category: row["filter_type"].presence, part_alias: row["part_alias"].presence,
      equivalence_group: row["equivalence_group"].presence, group_note: row["group_note"],
      crosses_to: row["crosses_to"], confidence: row["confidence"].presence, source: row["source"]
    )
    xref.update_columns(created_at: ts(row["created_at"]) || Time.current, updated_at: ts(row["updated_at"]) || Time.current)
    map!("filter_crossref", row["id"], "CarUs::PartCrossReference", xref.id)
    counts[:cross_references] += 1
  end
end

# ── Sanity checks: imported rows per source table must equal source counts ──
# (compares map-table rows, not table totals — the dev DB may already hold
# seed or production data that is none of the import's business)
expected = {
  "customers" => [ "CarOwner", counts[:car_owners], 11 ],
  "vehicles" => [ "CarUs::Vehicle", counts[:vehicles], 151 ],
  "jobs" => [ "CarUs::ServiceJob", counts[:service_jobs], 257 ],
  "job_parts" => [ "CarUs::JobPart", counts[:job_parts], 79 ],
  "labor_times" => [ "CarUs::LaborTime", counts[:labor_times], 79 ],
  "filter_crossref" => [ "CarUs::PartCrossReference", counts[:cross_references], 25 ]
}
puts "\n=== Waypoint import ==="
failures = []
expected.each do |table, (target_type, imported, source_count)|
  mapped = WaypointImportMap.where(source_table: table, target_type: target_type).count
  status = mapped == source_count ? "OK" : "MISMATCH (source #{source_count})"
  puts format("  %-15s imported %3d this run, mapped %3d  %s", table, imported, mapped, status)
  failures << table unless mapped == source_count
end
puts counts[:service_records] > 0 ? "  service_records derived: #{counts[:service_records]} this run" : "  service_records derived: 0 this run (already present)"
raise "SANITY CHECK FAILED: #{failures.join(', ')}" unless failures.empty?
puts "=== Import verified ==="
