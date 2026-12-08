class AddWaypointColumnsForImport < ActiveRecord::Migration[8.1]
  def change
    # car_owners — walk-in customers from the agent's `customers` table
    add_column :car_owners, :phone, :string
    add_column :car_owners, :notes, :text

    # car_us_vehicles — Waypoint's VIN-decode engine identity block + plate
    add_column :car_us_vehicles, :notes, :text
    add_column :car_us_vehicles, :engine_code, :string
    add_column :car_us_vehicles, :engine_vin_digit, :string
    add_column :car_us_vehicles, :engine_code_candidates, :text
    add_column :car_us_vehicles, :engine_code_status, :string
    add_column :car_us_vehicles, :engine_displacement, :string
    add_column :car_us_vehicles, :engine_cylinders, :string
    add_column :car_us_vehicles, :engine_identity, :string
    add_column :car_us_vehicles, :engine_split, :string
    add_column :car_us_vehicles, :engine_split_detail, :text
    add_column :car_us_vehicles, :needs_reverify, :string
    add_column :car_us_vehicles, :drive_type, :string
    add_column :car_us_vehicles, :body_class, :string
    add_column :car_us_vehicles, :plate, :string
    add_column :car_us_vehicles, :plate_state, :string
    add_column :car_us_vehicles, :generation, :string

    # car_us_service_jobs — shop-floor job detail from the agent's `jobs` table
    add_column :car_us_service_jobs, :job_number, :string
    add_column :car_us_service_jobs, :short_desc, :string
    add_column :car_us_service_jobs, :start_date, :datetime
    add_column :car_us_service_jobs, :end_date, :datetime
    add_column :car_us_service_jobs, :priority, :string
    add_column :car_us_service_jobs, :mileage_at_service, :integer
    add_column :car_us_service_jobs, :time_in_minutes, :integer
    add_column :car_us_service_jobs, :total_parts_cost, :decimal
    add_column :car_us_service_jobs, :total_labor_cost, :decimal
    add_column :car_us_service_jobs, :payment_status, :string
    add_column :car_us_service_jobs, :paid_on, :date
    add_column :car_us_service_jobs, :labor_type, :string

    # car_us_job_parts — part detail + soft deletes
    add_column :car_us_job_parts, :part_number, :string
    add_column :car_us_job_parts, :oem_number, :string
    add_column :car_us_job_parts, :supplier, :string
    add_column :car_us_job_parts, :notes, :text
    add_column :car_us_job_parts, :deleted_at, :datetime

    # car_us_part_cross_references — filter equivalence groups
    add_column :car_us_part_cross_references, :part_alias, :string
    add_column :car_us_part_cross_references, :equivalence_group, :string
    add_column :car_us_part_cross_references, :group_note, :text
    add_column :car_us_part_cross_references, :crosses_to, :text
    add_column :car_us_part_cross_references, :confidence, :string
    add_column :car_us_part_cross_references, :source, :text

    # Import bookkeeping: SQLite id -> Rails id map for idempotent re-runs
    create_table :waypoint_import_maps do |t|
      t.string :source_table, null: false
      t.integer :source_id, null: false
      t.string :target_type, null: false
      t.bigint :target_id, null: false
      t.timestamps
    end
    add_index :waypoint_import_maps, [:source_table, :source_id, :target_type], unique: true, name: "idx_waypoint_maps_unique"
  end
end
