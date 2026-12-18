# Raw SQL, so the migration never depends on SitePart::PARTS as it
# reads later; the feed keeps world_event_settings.visible.
class CreateSiteParts < ActiveRecord::Migration[8.1]
  def up
    create_table :site_parts do |t|
      t.string :slug, null: false
      t.boolean :enabled, null: false
      t.timestamps
    end
    add_index :site_parts, :slug, unique: true

    execute <<~SQL
      INSERT INTO site_parts (slug, enabled, created_at, updated_at) VALUES
        ('music', 1, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
        ('vidz', 1, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
        ('schedule', 1, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
        ('codex', 1, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
        ('handbook', 1, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
        ('logs', 1, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
        ('code', 1, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
        ('timeline', 1, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
        ('wire', 0, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
        ('uplink', 1, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
        ('grid', 0, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
        ('tactical', 0, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
        ('feed', COALESCE((SELECT visible FROM world_event_settings LIMIT 1), 0), CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
        ('terminal', 1, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
    SQL
  end

  def down
    drop_table :site_parts
  end
end
