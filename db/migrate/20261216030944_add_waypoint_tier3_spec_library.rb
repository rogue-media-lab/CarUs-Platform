# Waypoint Tier-3: the spec library (see ~/rogue/waypoint-agent/IMPORT_ANALYSIS.md)
#
# New tables import the researched-data moat from the Waypoint SQLite:
# fluids, transmissions, differentials, engine config ranges, DTC, procedures,
# job time entries, tickets, photos, shop inventory, batteries, plate history.
#
# Two existing tables get extensions:
# - car_us_vehicle_templates: the engine-identity block + research provenance
#   (the identity moves into the unique key - two engines can share
#   make/model/year/engine_size)
# - car_us_torque_specs: component_code / fastener_size / quantity (the
#   component+fastener key alone collides 7x in the source data)
class AddWaypointTier3SpecLibrary < ActiveRecord::Migration[8.1]
  def change
    # ── extensions ──────────────────────────────────────────────────────
    change_table :car_us_vehicle_templates do |t|
      t.string :oil_filter_part
      t.text   :oil_reset_instructions
      t.text   :additional_specs
      t.jsonb  :filters_json
      t.string :confidence
      t.text   :sources
      t.boolean :verified_on_vehicle, default: false, null: false
      t.datetime :researched_at
      t.string :researched_by
      t.string :engine_code
      t.string :engine_vin_digit
      t.string :engine_code_candidates
      t.string :engine_code_status
      t.string :engine_displacement
      t.string :engine_cylinders
      t.string :engine_identity
      t.string :engine_split
      t.jsonb  :engine_split_detail
      t.boolean :needs_reverify, default: false, null: false
    end
    remove_index :car_us_vehicle_templates, column: [:make, :model, :year, :engine_size],
                 name: "idx_vehicle_templates_on_make_model_year_engine"
    add_index :car_us_vehicle_templates, [:make, :model, :year, :engine_size, :engine_code],
              name: "idx_vehicle_templates_on_identity", unique: true

    # torque values are REAL in the source (e.g. 18.5) - integer truncates
    reversible do |dir|
      dir.up   { change_column :car_us_vehicle_templates, :drain_plug_torque_ft_lbs, :decimal, precision: 8, scale: 2 }
      dir.down { change_column :car_us_vehicle_templates, :drain_plug_torque_ft_lbs, :integer }
    end

    change_table :car_us_torque_specs do |t|
      t.string :component_code
      t.string :fastener_size
      t.integer :quantity
    end
    remove_index :car_us_torque_specs, column: [:component, :fastener],
                 name: "index_car_us_torque_specs_on_component_and_fastener"
    add_index :car_us_torque_specs, [:component, :fastener, :component_code],
              name: "idx_torque_specs_on_component_fastener_code", unique: true
    add_index :car_us_torque_specs, :component_code

    # ── new tables ──────────────────────────────────────────────────────
    create_table :car_us_engine_config_ranges do |t|
      t.string  :make, null: false
      t.string  :model, null: false
      t.string  :engine_code
      t.string  :displacement
      t.string  :cylinders
      t.string  :chassis
      t.integer :year_start, null: false
      t.integer :year_end
      t.string  :market, default: "US"
      t.string  :source
      t.boolean :us_market_checked, default: false, null: false
      t.string  :confidence
      t.text    :notes
      t.timestamps
    end
    add_index :car_us_engine_config_ranges, :engine_code
    add_index :car_us_engine_config_ranges, [:make, :model]

    create_table :car_us_transmission_specs do |t|
      t.integer :year, null: false
      t.string  :make, null: false
      t.string  :model, null: false
      t.string  :trim
      t.string  :engine_size
      t.string  :engine_code
      t.string  :transmission, null: false
      t.string  :transmission_fluid
      t.string  :transmission_fluid_qty
      t.string  :service_fill_qty
      t.string  :fill_basis
      t.string  :filter_part
      t.string  :filter_oem
      t.decimal :pan_drain_plug_torque_ft_lb, precision: 8, scale: 2
      t.jsonb   :additional_specs
      t.string  :confidence
      t.text    :sources
      t.boolean :verified_on_vehicle, default: false, null: false
      t.datetime :researched_at
      t.string  :researched_by
      t.timestamps
    end
    add_index :car_us_transmission_specs, [:make, :model, :year, :transmission]

    create_table :car_us_transmission_aliases do |t|
      t.string :alias_code, null: false
      t.string :canonical_code, null: false
      t.string :relationship, null: false
      t.string :maker
      t.text   :notes
      t.text   :sources
      t.text   :source_vendors
      t.string :confidence, default: "unverified"
      t.datetime :researched_at
      t.string :researched_by
      t.timestamps
    end
    add_index :car_us_transmission_aliases, [:alias_code, :canonical_code, :relationship], unique: true

    create_table :car_us_fluid_specs do |t|
      t.string :transmission_code, null: false
      t.string :oem_fluid_spec, null: false
      t.string :oem_fluid_canonical
      t.string :fluid_kind
      t.string :total_fill
      t.string :service_fill
      t.string :context
      t.text   :sources
      t.text   :source_vendors
      t.string :confidence, default: "unverified"
      t.boolean :verified_on_vehicle, default: false, null: false
      t.datetime :researched_at
      t.string :researched_by
      t.timestamps
    end
    add_index :car_us_fluid_specs, :transmission_code
    add_index :car_us_fluid_specs, :oem_fluid_spec

    create_table :car_us_fluid_applications do |t|
      t.string :make, null: false
      t.string :model, null: false
      t.string :years
      t.string :transmission_type
      t.string :oem_fluid_spec, null: false
      t.string :oem_fluid_canonical
      t.string :source_product
      t.string :source_vendor, null: false
      t.text   :sources
      t.string :confidence, default: "unverified"
      t.datetime :researched_at
      t.string :researched_by
      t.timestamps
    end
    add_index :car_us_fluid_applications, [:make, :model]
    add_index :car_us_fluid_applications, :oem_fluid_spec

    create_table :car_us_differential_specs do |t|
      t.integer :year
      t.string  :make, null: false
      t.string  :model, null: false
      t.string  :engine_size
      t.string  :axle_code
      t.string  :axle_size
      t.string  :position
      t.string  :variant
      t.boolean :limited_slip, default: false, null: false
      t.string  :fluid_weight
      t.string  :fluid_spec
      t.boolean :synthetic_required, default: false, null: false
      t.string  :capacity_pints
      t.string  :friction_modifier
      t.boolean :add_modifier_first
      t.decimal :fill_plug_torque_ft_lb, precision: 8, scale: 2
      t.text    :sources
      t.string  :confidence
      t.boolean :verified_on_vehicle, default: false, null: false
      t.text    :notes
      t.string  :researched_by
      t.timestamps
    end
    add_index :car_us_differential_specs, [:make, :model, :year]
    add_index :car_us_differential_specs, :axle_code

    create_table :car_us_dtc_codes do |t|
      t.string :code, null: false
      t.string :manufacturer
      t.text   :description
      t.string :system
      t.text   :notes
      t.string :source
      t.string :confidence
      t.timestamps
    end
    add_index :car_us_dtc_codes, :code

    create_table :car_us_dtc_events do |t|
      t.bigint :vehicle_id
      t.bigint :service_job_id
      t.string :code
      t.string :manufacturer
      t.date   :occurred_on
      t.string :status
      t.text   :symptoms
      t.text   :outcome
      t.boolean :resolved
      t.string :component_type
      t.string :component_code
      t.string :source
      t.datetime :created_at, null: false
    end
    add_index :car_us_dtc_events, :vehicle_id
    add_index :car_us_dtc_events, :service_job_id

    create_table :car_us_procedures do |t|
      t.bigint :service_job_id, null: false
      t.integer :step_number
      t.string  :title
      t.text    :description
      t.decimal :time_estimate_minutes, precision: 6, scale: 1
      t.string  :difficulty
      t.text    :tools_needed
      t.text    :pain_points
      t.text    :tips
      t.timestamps
    end
    add_index :car_us_procedures, :service_job_id

    create_table :car_us_job_time_entries do |t|
      t.bigint :service_job_id, null: false
      t.string :technician_name
      t.text   :task_description
      t.datetime :start_time
      t.datetime :end_time
      t.decimal :duration_minutes, precision: 8, scale: 2
      t.text   :notes
      t.datetime :created_at, null: false
    end
    add_index :car_us_job_time_entries, :service_job_id

    create_table :car_us_tickets do |t|
      t.string :ticket_number
      t.bigint :vehicle_id
      t.date   :opened_date
      t.integer :mileage
      t.text   :notes
      t.timestamps
    end
    add_index :car_us_tickets, :vehicle_id

    create_table :car_us_photos do |t|
      t.string :photo_type, null: false
      t.string :reference_type
      t.bigint :reference_id
      t.string :file_path
      t.text   :description
      t.datetime :created_at, null: false
    end
    add_index :car_us_photos, [:reference_type, :reference_id]

    create_table :car_us_shop_inventories do |t|
      t.string :brand
      t.string :part_number, null: false
      t.integer :quantity
      t.string :shelf
      t.datetime :observed_at
      t.string :source
    end
    add_index :car_us_shop_inventories, [:brand, :part_number]

    create_table :car_us_battery_groups do |t|
      t.string :group_code, null: false
      t.string :alt_codes
      t.string :bci_group
      t.string :technology
      t.decimal :length_in, precision: 5, scale: 2
      t.decimal :width_in, precision: 5, scale: 2
      t.decimal :height_in, precision: 5, scale: 2
      t.string :terminal_layout
      t.string :hold_down
      t.text   :notes
      t.datetime :created_at, null: false
    end

    create_table :car_us_battery_specs do |t|
      t.integer :year
      t.string :make
      t.string :model
      t.string :engine_size
      t.string :engine_code
      t.string :group_code
      t.integer :cca
      t.string :technology
      t.boolean :agm_required
      t.text   :sources
      t.string :confidence
      t.boolean :verified_on_vehicle, default: false, null: false
      t.text   :notes
      t.string :researched_by
      t.timestamps
    end
    add_index :car_us_battery_specs, [:make, :model, :year]

    create_table :car_us_plate_histories do |t|
      t.bigint :vehicle_id
      t.string :plate
      t.string :state
      t.date   :observed_on
      t.string :source
      t.text   :notes
      t.datetime :created_at, null: false
    end
    add_index :car_us_plate_histories, :vehicle_id
    add_index :car_us_plate_histories, :plate
  end
end