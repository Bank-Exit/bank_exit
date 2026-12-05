class DropRailsPulseTables < ActiveRecord::Migration[8.1]
  # Children first, so the foreign keys never block a drop.
  TABLES = %i[
    rails_pulse_operations
    rails_pulse_job_runs
    rails_pulse_jobs
    rails_pulse_summaries
    rails_pulse_requests
    rails_pulse_routes
    rails_pulse_queries
    rails_pulse_exception_occurrences
    rails_pulse_exception_groups
    rails_pulse_deployments
    rails_pulse_events
  ].freeze

  def up
    TABLES.each { |table| drop_table table, if_exists: true }
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
