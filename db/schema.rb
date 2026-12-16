# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_16_030944) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "action_text_rich_texts", force: :cascade do |t|
    t.string "name", null: false
    t.text "body"
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["record_type", "record_id", "name"], name: "index_action_text_rich_texts_uniqueness", unique: true
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "car_owners", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "shop_id"
    t.string "first_name"
    t.string "last_name"
    t.string "address"
    t.string "work_address"
    t.string "occupation"
    t.string "work_days"
    t.string "commute_type"
    t.string "onboarding_step"
    t.boolean "onboarding_completed"
    t.jsonb "onboarding_messages"
    t.string "phone"
    t.text "notes"
    t.index ["email"], name: "index_car_owners_on_email", unique: true
    t.index ["reset_password_token"], name: "index_car_owners_on_reset_password_token", unique: true
    t.index ["shop_id"], name: "index_car_owners_on_shop_id"
  end

  create_table "car_us_battery_groups", force: :cascade do |t|
    t.string "group_code", null: false
    t.string "alt_codes"
    t.string "bci_group"
    t.string "technology"
    t.decimal "length_in", precision: 5, scale: 2
    t.decimal "width_in", precision: 5, scale: 2
    t.decimal "height_in", precision: 5, scale: 2
    t.string "terminal_layout"
    t.string "hold_down"
    t.text "notes"
    t.datetime "created_at", null: false
  end

  create_table "car_us_battery_specs", force: :cascade do |t|
    t.integer "year"
    t.string "make"
    t.string "model"
    t.string "engine_size"
    t.string "engine_code"
    t.string "group_code"
    t.integer "cca"
    t.string "technology"
    t.boolean "agm_required"
    t.text "sources"
    t.string "confidence"
    t.boolean "verified_on_vehicle", default: false, null: false
    t.text "notes"
    t.string "researched_by"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["make", "model", "year"], name: "index_car_us_battery_specs_on_make_and_model_and_year"
  end

  create_table "car_us_booking_requests", force: :cascade do |t|
    t.bigint "vehicle_id", null: false
    t.string "service_type"
    t.date "preferred_date"
    t.string "preferred_time"
    t.text "notes"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "service_types"
    t.bigint "technician_id"
    t.datetime "shop_notified_at"
    t.integer "flash_alert_id"
    t.index ["technician_id"], name: "index_car_us_booking_requests_on_technician_id"
    t.index ["vehicle_id"], name: "index_car_us_booking_requests_on_vehicle_id"
  end

  create_table "car_us_concerns", force: :cascade do |t|
    t.bigint "vehicle_id", null: false
    t.string "title"
    t.text "description"
    t.string "severity"
    t.string "flagged_by"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["vehicle_id"], name: "index_car_us_concerns_on_vehicle_id"
  end

  create_table "car_us_conversations", force: :cascade do |t|
    t.bigint "technician_id", null: false
    t.bigint "vehicle_id"
    t.string "title"
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["technician_id"], name: "index_car_us_conversations_on_technician_id"
    t.index ["vehicle_id"], name: "index_car_us_conversations_on_vehicle_id"
  end

  create_table "car_us_coupons", force: :cascade do |t|
    t.bigint "shop_id"
    t.string "code"
    t.string "barcode"
    t.text "description"
    t.datetime "expires_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["shop_id"], name: "index_car_us_coupons_on_shop_id"
  end

  create_table "car_us_differential_specs", force: :cascade do |t|
    t.integer "year"
    t.string "make", null: false
    t.string "model", null: false
    t.string "engine_size"
    t.string "axle_code"
    t.string "axle_size"
    t.string "position"
    t.string "variant"
    t.boolean "limited_slip", default: false, null: false
    t.string "fluid_weight"
    t.string "fluid_spec"
    t.boolean "synthetic_required", default: false, null: false
    t.string "capacity_pints"
    t.string "friction_modifier"
    t.boolean "add_modifier_first"
    t.decimal "fill_plug_torque_ft_lb", precision: 8, scale: 2
    t.text "sources"
    t.string "confidence"
    t.boolean "verified_on_vehicle", default: false, null: false
    t.text "notes"
    t.string "researched_by"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["axle_code"], name: "index_car_us_differential_specs_on_axle_code"
    t.index ["make", "model", "year"], name: "index_car_us_differential_specs_on_make_and_model_and_year"
  end

  create_table "car_us_dtc_codes", force: :cascade do |t|
    t.string "code", null: false
    t.string "manufacturer"
    t.text "description"
    t.string "system"
    t.text "notes"
    t.string "source"
    t.string "confidence"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_car_us_dtc_codes_on_code"
  end

  create_table "car_us_dtc_events", force: :cascade do |t|
    t.bigint "vehicle_id"
    t.bigint "service_job_id"
    t.string "code"
    t.string "manufacturer"
    t.date "occurred_on"
    t.string "status"
    t.text "symptoms"
    t.text "outcome"
    t.boolean "resolved"
    t.string "component_type"
    t.string "component_code"
    t.string "source"
    t.datetime "created_at", null: false
    t.index ["service_job_id"], name: "index_car_us_dtc_events_on_service_job_id"
    t.index ["vehicle_id"], name: "index_car_us_dtc_events_on_vehicle_id"
  end

  create_table "car_us_engine_config_ranges", force: :cascade do |t|
    t.string "make", null: false
    t.string "model", null: false
    t.string "engine_code"
    t.string "displacement"
    t.string "cylinders"
    t.string "chassis"
    t.integer "year_start", null: false
    t.integer "year_end"
    t.string "market", default: "US"
    t.string "source"
    t.boolean "us_market_checked", default: false, null: false
    t.string "confidence"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["engine_code"], name: "index_car_us_engine_config_ranges_on_engine_code"
    t.index ["make", "model"], name: "index_car_us_engine_config_ranges_on_make_and_model"
  end

  create_table "car_us_flash_alerts", force: :cascade do |t|
    t.bigint "shop_id", null: false
    t.bigint "technician_id", null: false
    t.string "title"
    t.text "description"
    t.integer "discount_percentage"
    t.integer "duration_hours"
    t.string "code"
    t.datetime "expires_at"
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["shop_id"], name: "index_car_us_flash_alerts_on_shop_id"
    t.index ["technician_id"], name: "index_car_us_flash_alerts_on_technician_id"
  end

  create_table "car_us_fluid_applications", force: :cascade do |t|
    t.string "make", null: false
    t.string "model", null: false
    t.string "years"
    t.string "transmission_type"
    t.string "oem_fluid_spec", null: false
    t.string "oem_fluid_canonical"
    t.string "source_product"
    t.string "source_vendor", null: false
    t.text "sources"
    t.string "confidence", default: "unverified"
    t.datetime "researched_at"
    t.string "researched_by"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["make", "model"], name: "index_car_us_fluid_applications_on_make_and_model"
    t.index ["oem_fluid_spec"], name: "index_car_us_fluid_applications_on_oem_fluid_spec"
  end

  create_table "car_us_fluid_specs", force: :cascade do |t|
    t.string "transmission_code", null: false
    t.string "oem_fluid_spec", null: false
    t.string "oem_fluid_canonical"
    t.string "fluid_kind"
    t.string "total_fill"
    t.string "service_fill"
    t.string "context"
    t.text "sources"
    t.text "source_vendors"
    t.string "confidence", default: "unverified"
    t.boolean "verified_on_vehicle", default: false, null: false
    t.datetime "researched_at"
    t.string "researched_by"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["oem_fluid_spec"], name: "index_car_us_fluid_specs_on_oem_fluid_spec"
    t.index ["transmission_code"], name: "index_car_us_fluid_specs_on_transmission_code"
  end

  create_table "car_us_job_parts", force: :cascade do |t|
    t.bigint "service_job_id", null: false
    t.string "name", null: false
    t.decimal "quantity", precision: 6, scale: 2, default: "1.0"
    t.decimal "cost", precision: 8, scale: 2
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "part_number"
    t.string "oem_number"
    t.string "supplier"
    t.text "notes"
    t.datetime "deleted_at"
    t.index ["service_job_id"], name: "index_car_us_job_parts_on_service_job_id"
  end

  create_table "car_us_job_time_entries", force: :cascade do |t|
    t.bigint "service_job_id", null: false
    t.string "technician_name"
    t.text "task_description"
    t.datetime "start_time"
    t.datetime "end_time"
    t.decimal "duration_minutes", precision: 8, scale: 2
    t.text "notes"
    t.datetime "created_at", null: false
    t.index ["service_job_id"], name: "index_car_us_job_time_entries_on_service_job_id"
  end

  create_table "car_us_labor_times", force: :cascade do |t|
    t.string "service", null: false
    t.string "category"
    t.decimal "hours", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "make"
    t.string "model"
    t.integer "year_start"
    t.integer "year_end"
    t.string "engine_size"
    t.string "generation"
    t.index ["make", "model"], name: "index_car_us_labor_times_on_make_and_model"
    t.index ["service", "make", "model", "year_start", "year_end"], name: "index_car_us_labor_times_on_service_and_vehicle", unique: true
  end

  create_table "car_us_messages", force: :cascade do |t|
    t.bigint "conversation_id", null: false
    t.string "role", default: "tech", null: false
    t.text "content"
    t.jsonb "metadata"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["conversation_id"], name: "index_car_us_messages_on_conversation_id"
  end

  create_table "car_us_notifications", force: :cascade do |t|
    t.bigint "car_owner_id", null: false
    t.string "title"
    t.text "body"
    t.boolean "read"
    t.string "category"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["car_owner_id"], name: "index_car_us_notifications_on_car_owner_id"
  end

  create_table "car_us_part_cross_references", force: :cascade do |t|
    t.string "oem_number", null: false
    t.string "brand", null: false
    t.string "brand_number", null: false
    t.string "part_category"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "part_alias"
    t.string "equivalence_group"
    t.text "group_note"
    t.text "crosses_to"
    t.string "confidence"
    t.text "source"
    t.index ["oem_number", "brand"], name: "idx_cross_refs_on_oem_and_brand", unique: true
  end

  create_table "car_us_photos", force: :cascade do |t|
    t.string "photo_type", null: false
    t.string "reference_type"
    t.bigint "reference_id"
    t.string "file_path"
    t.text "description"
    t.datetime "created_at", null: false
    t.index ["reference_type", "reference_id"], name: "index_car_us_photos_on_reference_type_and_reference_id"
  end

  create_table "car_us_plate_histories", force: :cascade do |t|
    t.bigint "vehicle_id"
    t.string "plate"
    t.string "state"
    t.date "observed_on"
    t.string "source"
    t.text "notes"
    t.datetime "created_at", null: false
    t.index ["plate"], name: "index_car_us_plate_histories_on_plate"
    t.index ["vehicle_id"], name: "index_car_us_plate_histories_on_vehicle_id"
  end

  create_table "car_us_procedures", force: :cascade do |t|
    t.bigint "service_job_id", null: false
    t.integer "step_number"
    t.string "title"
    t.text "description"
    t.decimal "time_estimate_minutes", precision: 6, scale: 1
    t.string "difficulty"
    t.text "tools_needed"
    t.text "pain_points"
    t.text "tips"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["service_job_id"], name: "index_car_us_procedures_on_service_job_id"
  end

  create_table "car_us_redemptions", force: :cascade do |t|
    t.string "redeemable_type", null: false
    t.bigint "redeemable_id", null: false
    t.bigint "car_owner_id", null: false
    t.bigint "shop_id", null: false
    t.bigint "technician_id"
    t.datetime "redeemed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["car_owner_id"], name: "index_car_us_redemptions_on_car_owner_id"
    t.index ["redeemable_type", "redeemable_id"], name: "index_car_us_redemptions_on_redeemable"
    t.index ["shop_id"], name: "index_car_us_redemptions_on_shop_id"
    t.index ["technician_id"], name: "index_car_us_redemptions_on_technician_id"
  end

  create_table "car_us_service_jobs", force: :cascade do |t|
    t.bigint "vehicle_id", null: false
    t.bigint "technician_id", null: false
    t.string "description", null: false
    t.decimal "book_hours", precision: 4, scale: 2
    t.string "status", default: "open", null: false
    t.text "notes"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "job_number"
    t.string "short_desc"
    t.datetime "start_date"
    t.datetime "end_date"
    t.string "priority"
    t.integer "mileage_at_service"
    t.integer "time_in_minutes"
    t.decimal "total_parts_cost"
    t.decimal "total_labor_cost"
    t.string "payment_status"
    t.date "paid_on"
    t.string "labor_type"
    t.index ["technician_id"], name: "index_car_us_service_jobs_on_technician_id"
    t.index ["vehicle_id"], name: "index_car_us_service_jobs_on_vehicle_id"
  end

  create_table "car_us_service_parts", force: :cascade do |t|
    t.string "service", null: false
    t.string "part_name", null: false
    t.string "part_number"
    t.string "oem_number"
    t.string "brand"
    t.string "position"
    t.decimal "quantity", precision: 6, scale: 2, default: "1.0"
    t.decimal "unit_cost", precision: 8, scale: 2
    t.string "supplier"
    t.string "source"
    t.string "confidence", default: "single_source"
    t.boolean "verified_on_vehicle", default: false, null: false
    t.text "notes"
    t.string "make"
    t.string "model"
    t.integer "year_start"
    t.integer "year_end"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["make", "model"], name: "index_car_us_service_parts_on_make_and_model"
    t.index ["service", "part_name", "make", "model", "year_start", "year_end"], name: "index_car_us_service_parts_on_service_and_vehicle", unique: true
    t.index ["service"], name: "index_car_us_service_parts_on_service"
  end

  create_table "car_us_service_records", force: :cascade do |t|
    t.bigint "vehicle_id", null: false
    t.date "service_date"
    t.integer "mileage"
    t.text "description"
    t.string "technician_name"
    t.decimal "cost"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["vehicle_id"], name: "index_car_us_service_records_on_vehicle_id"
  end

  create_table "car_us_services", force: :cascade do |t|
    t.bigint "shop_id", null: false
    t.string "name"
    t.text "description"
    t.decimal "price"
    t.integer "duration_minutes"
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["shop_id"], name: "index_car_us_services_on_shop_id"
  end

  create_table "car_us_shop_inventories", force: :cascade do |t|
    t.string "brand"
    t.string "part_number", null: false
    t.integer "quantity"
    t.string "shelf"
    t.datetime "observed_at"
    t.string "source"
    t.index ["brand", "part_number"], name: "index_car_us_shop_inventories_on_brand_and_part_number"
  end

  create_table "car_us_shop_parts", force: :cascade do |t|
    t.bigint "shop_id", null: false
    t.bigint "vehicle_template_id"
    t.string "part_category", null: false
    t.string "oem_number"
    t.string "shop_number", null: false
    t.string "brand"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["shop_id", "vehicle_template_id", "part_category"], name: "idx_shop_parts_on_shop_template_category", unique: true
    t.index ["shop_id"], name: "index_car_us_shop_parts_on_shop_id"
    t.index ["vehicle_template_id"], name: "index_car_us_shop_parts_on_vehicle_template_id"
  end

  create_table "car_us_shops", force: :cascade do |t|
    t.string "name"
    t.string "slug"
    t.string "address"
    t.string "phone"
    t.string "email"
    t.string "website"
    t.text "description"
    t.boolean "active"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "settings", default: {}
    t.boolean "auto_update_parts", default: false, null: false
  end

  create_table "car_us_tickets", force: :cascade do |t|
    t.string "ticket_number"
    t.bigint "vehicle_id"
    t.date "opened_date"
    t.integer "mileage"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["vehicle_id"], name: "index_car_us_tickets_on_vehicle_id"
  end

  create_table "car_us_torque_specs", force: :cascade do |t|
    t.string "component", null: false
    t.string "fastener", null: false
    t.decimal "value", precision: 8, scale: 2, null: false
    t.string "unit", default: "ft-lb", null: false
    t.string "applies_to"
    t.string "source"
    t.string "confidence", default: "single_source"
    t.boolean "verified_on_vehicle", default: false, null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "component_code"
    t.string "fastener_size"
    t.integer "quantity"
    t.index ["component", "fastener", "component_code"], name: "idx_torque_specs_on_component_fastener_code", unique: true
    t.index ["component"], name: "index_car_us_torque_specs_on_component"
    t.index ["component_code"], name: "index_car_us_torque_specs_on_component_code"
  end

  create_table "car_us_transmission_aliases", force: :cascade do |t|
    t.string "alias_code", null: false
    t.string "canonical_code", null: false
    t.string "relationship", null: false
    t.string "maker"
    t.text "notes"
    t.text "sources"
    t.text "source_vendors"
    t.string "confidence", default: "unverified"
    t.datetime "researched_at"
    t.string "researched_by"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["alias_code", "canonical_code", "relationship"], name: "idx_on_alias_code_canonical_code_relationship_127232c37f", unique: true
  end

  create_table "car_us_transmission_specs", force: :cascade do |t|
    t.integer "year", null: false
    t.string "make", null: false
    t.string "model", null: false
    t.string "trim"
    t.string "engine_size"
    t.string "engine_code"
    t.string "transmission", null: false
    t.string "transmission_fluid"
    t.string "transmission_fluid_qty"
    t.string "service_fill_qty"
    t.string "fill_basis"
    t.string "filter_part"
    t.string "filter_oem"
    t.decimal "pan_drain_plug_torque_ft_lb", precision: 8, scale: 2
    t.jsonb "additional_specs"
    t.string "confidence"
    t.text "sources"
    t.boolean "verified_on_vehicle", default: false, null: false
    t.datetime "researched_at"
    t.string "researched_by"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["make", "model", "year", "transmission"], name: "idx_on_make_model_year_transmission_e5683b6e90"
  end

  create_table "car_us_vehicle_templates", force: :cascade do |t|
    t.string "make", null: false
    t.string "model", null: false
    t.integer "year", null: false
    t.string "engine_size"
    t.string "trim"
    t.string "oil_weight"
    t.decimal "oil_capacity_qts", precision: 4, scale: 1
    t.string "coolant_type"
    t.string "transmission_fluid_spec"
    t.string "brake_fluid_spec"
    t.string "oil_filter_oem"
    t.string "cabin_air_filter_oem"
    t.string "engine_air_filter_oem"
    t.decimal "drain_plug_torque_ft_lbs", precision: 8, scale: 2
    t.string "spark_plug_spec"
    t.string "tire_size"
    t.integer "tire_pressure_f"
    t.integer "tire_pressure_r"
    t.text "ai_difficulty_notes"
    t.jsonb "ai_suggestions"
    t.string "source", default: "ai_generated", null: false
    t.bigint "verified_by_shop_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "oil_filter_part"
    t.text "oil_reset_instructions"
    t.text "additional_specs"
    t.jsonb "filters_json"
    t.string "confidence"
    t.text "sources"
    t.boolean "verified_on_vehicle", default: false, null: false
    t.datetime "researched_at"
    t.string "researched_by"
    t.string "engine_code"
    t.string "engine_vin_digit"
    t.string "engine_code_candidates"
    t.string "engine_code_status"
    t.string "engine_displacement"
    t.string "engine_cylinders"
    t.string "engine_identity"
    t.string "engine_split"
    t.jsonb "engine_split_detail"
    t.boolean "needs_reverify", default: false, null: false
    t.index ["make", "model", "year", "engine_size", "engine_code"], name: "idx_vehicle_templates_on_identity", unique: true
    t.index ["verified_by_shop_id"], name: "index_car_us_vehicle_templates_on_verified_by_shop_id"
  end

  create_table "car_us_vehicles", force: :cascade do |t|
    t.bigint "car_owner_id"
    t.string "vin"
    t.integer "year"
    t.string "make"
    t.string "model"
    t.string "trim"
    t.string "engine_size"
    t.string "transmission"
    t.integer "mileage"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "ai_specs"
    t.text "ai_suggestions"
    t.text "ai_plain_english"
    t.text "ai_difficulty_notes"
    t.datetime "last_lookup_at"
    t.integer "looked_up_by"
    t.jsonb "chat_messages"
    t.jsonb "ai_personality", default: {}
    t.text "notes"
    t.string "engine_code"
    t.string "engine_vin_digit"
    t.text "engine_code_candidates"
    t.string "engine_code_status"
    t.string "engine_displacement"
    t.string "engine_cylinders"
    t.string "engine_identity"
    t.string "engine_split"
    t.text "engine_split_detail"
    t.string "needs_reverify"
    t.string "drive_type"
    t.string "body_class"
    t.string "plate"
    t.string "plate_state"
    t.string "generation"
    t.index ["car_owner_id"], name: "index_car_us_vehicles_on_car_owner_id"
    t.index ["vin"], name: "index_car_us_vehicles_on_vin", unique: true
  end

  create_table "solid_cable_messages", force: :cascade do |t|
    t.binary "channel", null: false
    t.binary "payload", null: false
    t.datetime "created_at", null: false
    t.bigint "channel_hash", null: false
    t.index ["channel"], name: "index_solid_cable_messages_on_channel"
    t.index ["channel_hash"], name: "index_solid_cable_messages_on_channel_hash"
    t.index ["created_at"], name: "index_solid_cable_messages_on_created_at"
  end

  create_table "solid_cache_entries", force: :cascade do |t|
    t.binary "key", null: false
    t.binary "value", null: false
    t.datetime "created_at", null: false
    t.bigint "key_hash", null: false
    t.integer "byte_size", null: false
    t.index ["byte_size"], name: "index_solid_cache_entries_on_byte_size"
    t.index ["key_hash", "byte_size"], name: "index_solid_cache_entries_on_key_hash_and_byte_size"
    t.index ["key_hash"], name: "index_solid_cache_entries_on_key_hash", unique: true
  end

  create_table "solid_queue_blocked_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.string "concurrency_key", null: false
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.index ["concurrency_key", "priority", "job_id"], name: "index_solid_queue_blocked_executions_for_release"
    t.index ["expires_at", "concurrency_key"], name: "index_solid_queue_blocked_executions_for_maintenance"
    t.index ["job_id"], name: "index_solid_queue_blocked_executions_on_job_id", unique: true
  end

  create_table "solid_queue_claimed_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.bigint "process_id"
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_claimed_executions_on_job_id", unique: true
    t.index ["process_id", "job_id"], name: "index_solid_queue_claimed_executions_on_process_id_and_job_id"
  end

  create_table "solid_queue_failed_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.text "error"
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_failed_executions_on_job_id", unique: true
  end

  create_table "solid_queue_jobs", force: :cascade do |t|
    t.string "queue_name", null: false
    t.string "class_name", null: false
    t.text "arguments"
    t.integer "priority", default: 0, null: false
    t.string "active_job_id"
    t.datetime "scheduled_at"
    t.datetime "finished_at"
    t.string "concurrency_key"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active_job_id"], name: "index_solid_queue_jobs_on_active_job_id"
    t.index ["class_name"], name: "index_solid_queue_jobs_on_class_name"
    t.index ["finished_at"], name: "index_solid_queue_jobs_on_finished_at"
    t.index ["queue_name", "finished_at"], name: "index_solid_queue_jobs_for_filtering"
    t.index ["scheduled_at", "finished_at"], name: "index_solid_queue_jobs_for_alerting"
  end

  create_table "solid_queue_pauses", force: :cascade do |t|
    t.string "queue_name", null: false
    t.datetime "created_at", null: false
    t.index ["queue_name"], name: "index_solid_queue_pauses_on_queue_name", unique: true
  end

  create_table "solid_queue_processes", force: :cascade do |t|
    t.string "kind", null: false
    t.datetime "last_heartbeat_at", null: false
    t.bigint "supervisor_id"
    t.integer "pid", null: false
    t.string "hostname"
    t.text "metadata"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.index ["last_heartbeat_at"], name: "index_solid_queue_processes_on_last_heartbeat_at"
    t.index ["name", "supervisor_id"], name: "index_solid_queue_processes_on_name_and_supervisor_id", unique: true
    t.index ["supervisor_id"], name: "index_solid_queue_processes_on_supervisor_id"
  end

  create_table "solid_queue_ready_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_ready_executions_on_job_id", unique: true
    t.index ["priority", "job_id"], name: "index_solid_queue_poll_all"
    t.index ["queue_name", "priority", "job_id"], name: "index_solid_queue_poll_by_queue"
  end

  create_table "solid_queue_recurring_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "task_key", null: false
    t.datetime "run_at", null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_recurring_executions_on_job_id", unique: true
    t.index ["task_key", "run_at"], name: "index_solid_queue_recurring_executions_on_task_key_and_run_at", unique: true
  end

  create_table "solid_queue_recurring_tasks", force: :cascade do |t|
    t.string "key", null: false
    t.string "schedule", null: false
    t.string "command", limit: 2048
    t.string "class_name"
    t.text "arguments"
    t.string "queue_name"
    t.integer "priority", default: 0
    t.boolean "static", default: true, null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_solid_queue_recurring_tasks_on_key", unique: true
    t.index ["static"], name: "index_solid_queue_recurring_tasks_on_static"
  end

  create_table "solid_queue_scheduled_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.datetime "scheduled_at", null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_scheduled_executions_on_job_id", unique: true
    t.index ["scheduled_at", "priority", "job_id"], name: "index_solid_queue_dispatch_all"
  end

  create_table "solid_queue_semaphores", force: :cascade do |t|
    t.string "key", null: false
    t.integer "value", default: 1, null: false
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["expires_at"], name: "index_solid_queue_semaphores_on_expires_at"
    t.index ["key", "value"], name: "index_solid_queue_semaphores_on_key_and_value"
    t.index ["key"], name: "index_solid_queue_semaphores_on_key", unique: true
  end

  create_table "technicians", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "shop_id", null: false
    t.string "role", default: "tech", null: false
    t.decimal "preferred_hours", precision: 5, scale: 2, default: "40.0"
    t.decimal "target_hours", precision: 5, scale: 2
    t.jsonb "target_service_ids", default: []
    t.index ["email"], name: "index_technicians_on_email", unique: true
    t.index ["reset_password_token"], name: "index_technicians_on_reset_password_token", unique: true
    t.index ["role"], name: "index_technicians_on_role"
    t.index ["shop_id"], name: "index_technicians_on_shop_id"
  end

  create_table "waypoint_import_maps", force: :cascade do |t|
    t.string "source_table", null: false
    t.integer "source_id", null: false
    t.string "target_type", null: false
    t.bigint "target_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["source_table", "source_id", "target_type"], name: "idx_waypoint_maps_unique", unique: true
  end

  create_table "waypoint_jobs", force: :cascade do |t|
    t.string "door", default: "app"
    t.text "raw_capture"
    t.integer "vehicle_year"
    t.string "vehicle_make"
    t.string "vehicle_model"
    t.integer "mileage"
    t.string "service", null: false
    t.decimal "labor_hours", precision: 6, scale: 2
    t.decimal "labor_rate", precision: 8, scale: 2
    t.decimal "labor_total", precision: 10, scale: 2
    t.decimal "parts_total", precision: 10, scale: 2
    t.decimal "total", precision: 10, scale: 2
    t.jsonb "parts", default: []
    t.jsonb "torque", default: []
    t.jsonb "gaps", default: []
    t.string "status", default: "quoted", null: false
    t.datetime "quoted_at"
    t.datetime "completed_at"
    t.datetime "paid_on"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "vin"
    t.string "plate"
    t.string "plate_state"
    t.string "vehicle_color"
    t.string "vehicle_engine"
    t.string "customer_name"
    t.string "customer_phone"
    t.string "customer_address"
    t.index ["created_at"], name: "index_waypoint_jobs_on_created_at"
    t.index ["customer_name"], name: "index_waypoint_jobs_on_customer_name"
    t.index ["plate"], name: "index_waypoint_jobs_on_plate"
    t.index ["status"], name: "index_waypoint_jobs_on_status"
    t.index ["vehicle_make", "vehicle_model"], name: "index_waypoint_jobs_on_vehicle_make_and_vehicle_model"
    t.index ["vin"], name: "index_waypoint_jobs_on_vin"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "car_owners", "car_us_shops", column: "shop_id"
  add_foreign_key "car_us_booking_requests", "car_us_vehicles", column: "vehicle_id"
  add_foreign_key "car_us_booking_requests", "technicians"
  add_foreign_key "car_us_concerns", "car_us_vehicles", column: "vehicle_id"
  add_foreign_key "car_us_conversations", "car_us_vehicles", column: "vehicle_id"
  add_foreign_key "car_us_conversations", "technicians"
  add_foreign_key "car_us_coupons", "car_us_shops", column: "shop_id"
  add_foreign_key "car_us_flash_alerts", "car_us_shops", column: "shop_id"
  add_foreign_key "car_us_flash_alerts", "technicians"
  add_foreign_key "car_us_job_parts", "car_us_service_jobs", column: "service_job_id"
  add_foreign_key "car_us_messages", "car_us_conversations", column: "conversation_id"
  add_foreign_key "car_us_notifications", "car_owners"
  add_foreign_key "car_us_redemptions", "car_owners"
  add_foreign_key "car_us_redemptions", "car_us_shops", column: "shop_id"
  add_foreign_key "car_us_redemptions", "technicians"
  add_foreign_key "car_us_service_jobs", "car_us_vehicles", column: "vehicle_id"
  add_foreign_key "car_us_service_jobs", "technicians"
  add_foreign_key "car_us_service_records", "car_us_vehicles", column: "vehicle_id"
  add_foreign_key "car_us_services", "car_us_shops", column: "shop_id"
  add_foreign_key "car_us_shop_parts", "car_us_shops", column: "shop_id"
  add_foreign_key "car_us_shop_parts", "car_us_vehicle_templates", column: "vehicle_template_id"
  add_foreign_key "car_us_vehicle_templates", "car_us_shops", column: "verified_by_shop_id"
  add_foreign_key "car_us_vehicles", "car_owners"
  add_foreign_key "solid_queue_blocked_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_claimed_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_failed_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_ready_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_recurring_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_scheduled_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "technicians", "car_us_shops", column: "shop_id"
end
