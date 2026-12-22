class NormalizeIncidentTimePositions < ActiveRecord::Migration[8.1]
  def up
    execute <<~SQL
      UPDATE incident_times
      SET position = ranked.new_position
      FROM (
        SELECT
          id,
          ROW_NUMBER() OVER (
            PARTITION BY incident_id
            ORDER BY position, id
          ) AS new_position
        FROM incident_times
      ) AS ranked
      WHERE incident_times.id = ranked.id
        AND incident_times.position IS DISTINCT FROM ranked.new_position;
    SQL
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
