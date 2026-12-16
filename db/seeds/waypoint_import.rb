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

def json_or_nil(value)
  return nil if value.nil? || value.to_s.strip.empty?
  JSON.parse(value)
rescue JSON::ParserError
  nil
end

# SQLite booleans arrive as 0/1/nil integers
def bl(value)
  return nil if value.nil?
  value == 1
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

  # ── Tier 3: the spec library ───────────────────────────────────────────────
  # The researched-data moat: everything a tech needs to DO the job.

  # config_ranges -> car_us_engine_config_ranges (VIN decode fuel)
  sqlite.execute("SELECT * FROM config_ranges ORDER BY id").each do |row|
    next if map_for("config_ranges", row["id"], "CarUs::EngineConfigRange")
    cr = CarUs::EngineConfigRange.create!(
      make: row["make"], model: row["model"], engine_code: row["engine_code"].presence,
      displacement: row["displacement"].presence, cylinders: row["cylinders"].presence,
      chassis: row["chassis"].presence,
      year_start: row["year_start"], year_end: row["year_end"],
      market: row["market"].presence, source: row["source"].presence,
      us_market_checked: bl(row["us_market_checked"]) || false,
      confidence: row["confidence"].presence, notes: row["notes"].presence
    )
    cr.update_columns(created_at: ts(row["created_at"]) || Time.current, updated_at: ts(row["updated_at"]) || Time.current)
    map!("config_ranges", row["id"], "CarUs::EngineConfigRange", cr.id)
    counts[:config_ranges] += 1
  end

  # fluid_specs -> car_us_fluid_specs
  sqlite.execute("SELECT * FROM fluid_specs ORDER BY id").each do |row|
    next if map_for("fluid_specs", row["id"], "CarUs::FluidSpec")
    fs = CarUs::FluidSpec.create!(
      transmission_code: row["transmission_code"], oem_fluid_spec: row["oem_fluid_spec"],
      oem_fluid_canonical: row["oem_fluid_canonical"].presence, fluid_kind: row["fluid_kind"].presence,
      total_fill: row["total_fill"].presence, service_fill: row["service_fill"].presence,
      context: row["context"].presence, sources: row["sources"].presence,
      source_vendors: row["source_vendors"].presence, confidence: row["confidence"].presence,
      verified_on_vehicle: bl(row["verified_on_vehicle"]) || false,
      researched_at: ts(row["researched_at"]), researched_by: row["researched_by"].presence
    )
    fs.update_columns(created_at: ts(row["created_at"]) || Time.current, updated_at: ts(row["updated_at"]) || Time.current)
    map!("fluid_specs", row["id"], "CarUs::FluidSpec", fs.id)
    counts[:fluid_specs] += 1
  end

  # fluid_applications -> car_us_fluid_applications
  sqlite.execute("SELECT * FROM fluid_applications ORDER BY id").each do |row|
    next if map_for("fluid_applications", row["id"], "CarUs::FluidApplication")
    fa = CarUs::FluidApplication.create!(
      make: row["make"], model: row["model"], years: row["years"].presence,
      transmission_type: row["transmission_type"].presence, oem_fluid_spec: row["oem_fluid_spec"],
      oem_fluid_canonical: row["oem_fluid_canonical"].presence,
      source_product: row["source_product"].presence, source_vendor: row["source_vendor"],
      sources: row["sources"].presence, confidence: row["confidence"].presence,
      researched_at: ts(row["researched_at"]), researched_by: row["researched_by"].presence
    )
    fa.update_columns(created_at: ts(row["created_at"]) || Time.current, updated_at: ts(row["updated_at"]) || Time.current)
    map!("fluid_applications", row["id"], "CarUs::FluidApplication", fa.id)
    counts[:fluid_applications] += 1
  end

  # transmission_specs -> car_us_transmission_specs
  sqlite.execute("SELECT * FROM transmission_specs ORDER BY id").each do |row|
    next if map_for("transmission_specs", row["id"], "CarUs::TransmissionSpec")
    tr = CarUs::TransmissionSpec.create!(
      year: row["year"], make: row["make"], model: row["model"], trim: row["trim"].presence,
      engine_size: row["engine_size"].presence, engine_code: row["engine_code"].presence,
      transmission: row["transmission"], transmission_fluid: row["transmission_fluid"].presence,
      transmission_fluid_qty: row["transmission_fluid_qty"].presence,
      service_fill_qty: row["service_fill_qty"].presence, fill_basis: row["fill_basis"].presence,
      filter_part: row["filter_part"].presence, filter_oem: row["filter_oem"].presence,
      pan_drain_plug_torque_ft_lb: row["pan_drain_plug_torque_ft_lb"],
      additional_specs: json_or_nil(row["additional_specs"]),
      confidence: row["confidence"].presence, sources: row["sources"].presence,
      verified_on_vehicle: bl(row["verified_on_vehicle"]) || false,
      researched_at: ts(row["researched_at"]), researched_by: row["researched_by"].presence
    )
    tr.update_columns(created_at: ts(row["created_at"]) || Time.current, updated_at: ts(row["updated_at"]) || Time.current)
    map!("transmission_specs", row["id"], "CarUs::TransmissionSpec", tr.id)
    counts[:transmission_specs] += 1
  end

  # transmission_aliases -> car_us_transmission_aliases
  sqlite.execute("SELECT * FROM transmission_aliases ORDER BY id").each do |row|
    next if map_for("transmission_aliases", row["id"], "CarUs::TransmissionAlias")
    al = CarUs::TransmissionAlias.create!(
      alias_code: row["alias_code"], canonical_code: row["canonical_code"], relationship: row["relationship"],
      maker: row["maker"].presence, notes: row["notes"].presence, sources: row["sources"].presence,
      source_vendors: row["source_vendors"].presence, confidence: row["confidence"].presence,
      researched_at: ts(row["researched_at"]), researched_by: row["researched_by"].presence
    )
    al.update_columns(created_at: ts(row["created_at"]) || Time.current, updated_at: ts(row["updated_at"]) || Time.current)
    map!("transmission_aliases", row["id"], "CarUs::TransmissionAlias", al.id)
    counts[:transmission_aliases] += 1
  end

  # differential_specs -> car_us_differential_specs
  sqlite.execute("SELECT * FROM differential_specs ORDER BY id").each do |row|
    next if map_for("differential_specs", row["id"], "CarUs::DifferentialSpec")
    ds = CarUs::DifferentialSpec.create!(
      year: row["year"], make: row["make"], model: row["model"], engine_size: row["engine_size"].presence,
      axle_code: row["axle_code"].presence, axle_size: row["axle_size"].presence,
      position: row["position"].presence, variant: row["variant"].presence,
      limited_slip: bl(row["limited_slip"]) || false,
      fluid_weight: row["fluid_weight"].presence, fluid_spec: row["fluid_spec"].presence,
      synthetic_required: bl(row["synthetic_required"]) || false,
      capacity_pints: row["capacity_pints"].presence, friction_modifier: row["friction_modifier"].presence,
      add_modifier_first: bl(row["add_modifier_first"]),
      fill_plug_torque_ft_lb: row["fill_plug_torque_ft_lb"],
      sources: row["sources"].presence, confidence: row["confidence"].presence,
      verified_on_vehicle: bl(row["verified_on_vehicle"]) || false,
      notes: row["notes"].presence, researched_by: row["researched_by"].presence
    )
    ds.update_columns(created_at: ts(row["created_at"]) || Time.current, updated_at: ts(row["updated_at"]) || Time.current)
    map!("differential_specs", row["id"], "CarUs::DifferentialSpec", ds.id)
    counts[:differential_specs] += 1
  end

  # torque_specs -> car_us_torque_specs (component+fastener+code is the key)
  sqlite.execute("SELECT * FROM torque_specs ORDER BY id").each do |row|
    next if map_for("torque_specs", row["id"], "CarUs::TorqueSpec")
    tq = CarUs::TorqueSpec.create!(
      component: row["component_type"], component_code: row["component_code"].presence,
      fastener: row["fastener"], fastener_size: row["fastener_size"].presence,
      quantity: row["quantity"], value: row["value"], unit: row["unit"],
      applies_to: row["applies_to"].presence, source: row["source"].presence,
      confidence: row["confidence"].presence,
      verified_on_vehicle: bl(row["verified_on_vehicle"]) || false,
      notes: row["notes"].presence
    )
    tq.update_columns(created_at: ts(row["created_at"]) || Time.current, updated_at: ts(row["updated_at"]) || Time.current)
    map!("torque_specs", row["id"], "CarUs::TorqueSpec", tq.id)
    counts[:torque_specs] += 1
  end

  # vehicle_specs -> car_us_vehicle_templates (engine identity joins the key)
  sqlite.execute("SELECT * FROM vehicle_specs ORDER BY id").each do |row|
    next if map_for("vehicle_specs", row["id"], "CarUs::VehicleTemplate")
    tpl = CarUs::VehicleTemplate.create!(
      make: row["make"], model: row["model"], year: row["year"], trim: row["trim"].presence,
      engine_size: row["engine_size"].presence,
      oil_weight: row["oil_viscosity"].presence, oil_capacity_qts: row["oil_capacity_quarts"],
      coolant_type: row["coolant_type"].presence,
      oil_filter_oem: row["oil_filter_oem"].presence, oil_filter_part: row["oil_filter_part"].presence,
      drain_plug_torque_ft_lbs: row["drain_plug_torque_ft_lb"],
      spark_plug_spec: row["spark_plug_gap"].presence,
      oil_reset_instructions: row["oil_reset_instructions"].presence,
      additional_specs: row["additional_specs"].presence,
      filters_json: json_or_nil(row["filters_json"]),
      confidence: row["confidence"].presence, sources: row["sources"].presence,
      verified_on_vehicle: bl(row["verified_on_vehicle"]) || false,
      researched_at: ts(row["researched_at"]), researched_by: row["researched_by"].presence,
      engine_code: row["engine_code"].presence, engine_vin_digit: row["engine_vin_digit"].presence,
      engine_code_candidates: row["engine_code_candidates"].presence,
      engine_code_status: row["engine_code_status"].presence,
      engine_displacement: row["engine_displacement"].presence, engine_cylinders: row["engine_cylinders"].presence,
      engine_identity: row["engine_identity"].presence, engine_split: row["engine_split"].presence,
      engine_split_detail: json_or_nil(row["engine_split_detail"]),
      needs_reverify: bl(row["needs_reverify"]) || false,
      # specs researched by hand in the Waypoint era - curated, with sources
      # and confidence carried on the row (source list is validated in the model)
      source: "shop_curated"
    )
    tpl.update_columns(created_at: ts(row["created_at"]) || Time.current, updated_at: ts(row["updated_at"]) || Time.current)
    map!("vehicle_specs", row["id"], "CarUs::VehicleTemplate", tpl.id)
    counts[:vehicle_templates] += 1
  end

  # battery_groups + battery_specs
  sqlite.execute("SELECT * FROM battery_groups ORDER BY id").each do |row|
    next if map_for("battery_groups", row["id"], "CarUs::BatteryGroup")
    bg = CarUs::BatteryGroup.create!(
      group_code: row["group_code"], alt_codes: row["alt_codes"].presence, bci_group: row["bci_group"].presence,
      technology: row["technology"].presence,
      length_in: row["length_in"], width_in: row["width_in"], height_in: row["height_in"],
      terminal_layout: row["terminal_layout"].presence, hold_down: row["hold_down"].presence,
      notes: row["notes"].presence
    )
    bg.update_columns(created_at: ts(row["created_at"]) || Time.current)
    map!("battery_groups", row["id"], "CarUs::BatteryGroup", bg.id)
    counts[:battery_groups] += 1
  end
  sqlite.execute("SELECT * FROM battery_specs ORDER BY id").each do |row|
    next if map_for("battery_specs", row["id"], "CarUs::BatterySpec")
    bs = CarUs::BatterySpec.create!(
      year: row["year"], make: row["make"], model: row["model"], engine_size: row["engine_size"].presence,
      engine_code: row["engine_code"].presence, group_code: row["group_code"].presence,
      cca: row["cca"], technology: row["technology"].presence, agm_required: bl(row["agm_required"]),
      sources: row["sources"].presence, confidence: row["confidence"].presence,
      verified_on_vehicle: bl(row["verified_on_vehicle"]) || false,
      notes: row["notes"].presence, researched_by: row["researched_by"].presence
    )
    bs.update_columns(created_at: ts(row["created_at"]) || Time.current, updated_at: ts(row["updated_at"]) || Time.current)
    map!("battery_specs", row["id"], "CarUs::BatterySpec", bs.id)
    counts[:battery_specs] += 1
  end

  # dtc_library -> car_us_dtc_codes
  sqlite.execute("SELECT * FROM dtc_library ORDER BY id").each do |row|
    next if map_for("dtc_library", row["id"], "CarUs::DtcCode")
    dc = CarUs::DtcCode.create!(
      code: row["code"], manufacturer: row["manufacturer"].presence, description: row["description"].presence,
      system: row["system"].presence, notes: row["notes"].presence,
      source: row["source"].presence, confidence: row["confidence"].presence
    )
    dc.update_columns(created_at: ts(row["created_at"]) || Time.current, updated_at: ts(row["updated_at"]) || Time.current)
    map!("dtc_library", row["id"], "CarUs::DtcCode", dc.id)
    counts[:dtc_codes] += 1
  end

  # procedures -> car_us_procedures (jobs remapped)
  sqlite.execute("SELECT * FROM procedures ORDER BY id").each do |row|
    jmap = map_for("jobs", row["job_id"], "CarUs::ServiceJob")
    next if map_for("procedures", row["id"], "CarUs::Procedure")
    pr = CarUs::Procedure.create!(
      service_job_id: jmap&.target_id, step_number: row["step_number"], title: row["title"].presence,
      description: row["description"].presence, time_estimate_minutes: row["time_estimate_minutes"],
      difficulty: row["difficulty"].presence, tools_needed: row["tools_needed"].presence,
      pain_points: row["pain_points"].presence, tips: row["tips"].presence
    )
    pr.update_columns(created_at: ts(row["created_at"]) || Time.current, updated_at: ts(row["updated_at"]) || Time.current)
    map!("procedures", row["id"], "CarUs::Procedure", pr.id)
    counts[:procedures] += 1
  end

  # job_time_entries -> car_us_job_time_entries (jobs remapped)
  sqlite.execute("SELECT * FROM job_time_entries ORDER BY id").each do |row|
    jmap = map_for("jobs", row["job_id"], "CarUs::ServiceJob")
    next if map_for("job_time_entries", row["id"], "CarUs::JobTimeEntry")
    je = CarUs::JobTimeEntry.create!(
      service_job_id: jmap&.target_id, technician_name: row["technician"].presence,
      task_description: row["task_description"].presence,
      start_time: ts(row["start_time"]), end_time: ts(row["end_time"]),
      duration_minutes: row["duration_minutes"], notes: row["notes"].presence
    )
    je.update_columns(created_at: ts(row["created_at"]) || Time.current)
    map!("job_time_entries", row["id"], "CarUs::JobTimeEntry", je.id)
    counts[:job_time_entries] += 1
  end

  # dtc_events -> car_us_dtc_events (vehicle + job remapped)
  sqlite.execute("SELECT * FROM dtc_events ORDER BY id").each do |row|
    vmap = row["vehicle_id"] && map_for("vehicles", row["vehicle_id"], "CarUs::Vehicle")
    jmap = row["job_id"] && map_for("jobs", row["job_id"], "CarUs::ServiceJob")
    next if map_for("dtc_events", row["id"], "CarUs::DtcEvent")
    de = CarUs::DtcEvent.create!(
      vehicle_id: vmap&.target_id, service_job_id: jmap&.target_id,
      code: row["code"].presence, manufacturer: row["manufacturer"].presence,
      occurred_on: ts(row["occurred_on"])&.to_date, status: row["status"].presence,
      symptoms: row["symptoms"].presence, outcome: row["outcome"].presence,
      resolved: bl(row["resolved"]),
      component_type: row["component_type"].presence, component_code: row["component_code"].presence,
      source: row["source"].presence
    )
    de.update_columns(created_at: ts(row["created_at"]) || Time.current)
    map!("dtc_events", row["id"], "CarUs::DtcEvent", de.id)
    counts[:dtc_events] += 1
  end

  # tickets -> car_us_tickets (vehicle remapped)
  sqlite.execute("SELECT * FROM tickets ORDER BY id").each do |row|
    vmap = row["vehicle_id"] && map_for("vehicles", row["vehicle_id"], "CarUs::Vehicle")
    next if map_for("tickets", row["id"], "CarUs::Ticket")
    tk = CarUs::Ticket.create!(
      ticket_number: row["ticket_number"], vehicle_id: vmap&.target_id,
      opened_date: ts(row["opened_date"])&.to_date, mileage: row["mileage"], notes: row["notes"].presence
    )
    tk.update_columns(created_at: ts(row["created_at"]) || Time.current, updated_at: ts(row["updated_at"]) || Time.current)
    map!("tickets", row["id"], "CarUs::Ticket", tk.id)
    counts[:tickets] += 1
  end

  # plate_history -> car_us_plate_history (vehicle remapped)
  sqlite.execute("SELECT * FROM plate_history ORDER BY id").each do |row|
    vmap = row["vehicle_id"] && map_for("vehicles", row["vehicle_id"], "CarUs::Vehicle")
    next if map_for("plate_history", row["id"], "CarUs::PlateHistory")
    ph = CarUs::PlateHistory.create!(
      vehicle_id: vmap&.target_id, plate: row["plate"].presence, state: row["state"].presence,
      observed_on: ts(row["observed_on"])&.to_date, source: row["source"].presence, notes: row["notes"].presence
    )
    ph.update_columns(created_at: ts(row["created_at"]) || Time.current)
    map!("plate_history", row["id"], "CarUs::PlateHistory", ph.id)
    counts[:plate_history] += 1
  end

  # photos -> car_us_photos (rows only - FILES still live on the Thinkpad)
  sqlite.execute("SELECT * FROM photos ORDER BY id").each do |row|
    next if map_for("photos", row["id"], "CarUs::Photo")
    ref_type, ref_id =
      case row["photo_type"]
      when "vehicle" then [ "CarUs::Vehicle", map_for("vehicles", row["reference_id"], "CarUs::Vehicle")&.target_id ]
      when "job"     then [ "CarUs::ServiceJob", map_for("jobs", row["reference_id"], "CarUs::ServiceJob")&.target_id ]
      else [ row["photo_type"], nil ] # 'damage' references are ambiguous in the source
      end
    ph = CarUs::Photo.create!(
      photo_type: row["photo_type"], reference_type: ref_type, reference_id: ref_id,
      file_path: row["file_path"].presence, description: row["description"].presence
    )
    ph.update_columns(created_at: ts(row["created_at"]) || Time.current)
    map!("photos", row["id"], "CarUs::Photo", ph.id)
    counts[:photos] += 1
  end

  # filter_stock -> car_us_shop_inventory (POS territory: table now, UI later)
  sqlite.execute("SELECT * FROM filter_stock ORDER BY id").each do |row|
    next if map_for("filter_stock", row["id"], "CarUs::ShopInventory")
    inv = CarUs::ShopInventory.create!(
      brand: row["brand"].presence, part_number: row["part_number"], quantity: row["quantity"],
      shelf: row["shelf"].presence, observed_at: ts(row["observed_at"]), source: row["source"].presence
    )
    map!("filter_stock", row["id"], "CarUs::ShopInventory", inv.id)
    counts[:filter_stock] += 1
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
  "filter_crossref" => [ "CarUs::PartCrossReference", counts[:cross_references], 25 ],
  # ── Tier 3 ──
  "config_ranges" => [ "CarUs::EngineConfigRange", counts[:config_ranges], 244 ],
  "fluid_specs" => [ "CarUs::FluidSpec", counts[:fluid_specs], 761 ],
  "fluid_applications" => [ "CarUs::FluidApplication", counts[:fluid_applications], 468 ],
  "transmission_specs" => [ "CarUs::TransmissionSpec", counts[:transmission_specs], 162 ],
  "transmission_aliases" => [ "CarUs::TransmissionAlias", counts[:transmission_aliases], 19 ],
  "differential_specs" => [ "CarUs::DifferentialSpec", counts[:differential_specs], 81 ],
  "torque_specs" => [ "CarUs::TorqueSpec", counts[:torque_specs], 31 ],
  "vehicle_specs" => [ "CarUs::VehicleTemplate", counts[:vehicle_templates], 142 ],
  "battery_groups" => [ "CarUs::BatteryGroup", counts[:battery_groups], 1 ],
  "battery_specs" => [ "CarUs::BatterySpec", counts[:battery_specs], 1 ],
  "dtc_library" => [ "CarUs::DtcCode", counts[:dtc_codes], 5 ],
  "procedures" => [ "CarUs::Procedure", counts[:procedures], 124 ],
  "job_time_entries" => [ "CarUs::JobTimeEntry", counts[:job_time_entries], 26 ],
  "dtc_events" => [ "CarUs::DtcEvent", counts[:dtc_events], 3 ],
  "tickets" => [ "CarUs::Ticket", counts[:tickets], 3 ],
  "plate_history" => [ "CarUs::PlateHistory", counts[:plate_history], 1 ],
  "photos" => [ "CarUs::Photo", counts[:photos], 7 ],
  "filter_stock" => [ "CarUs::ShopInventory", counts[:filter_stock], 15 ]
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
