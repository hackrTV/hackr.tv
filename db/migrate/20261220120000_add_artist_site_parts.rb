# Raw SQL, as in CreateSiteParts: both artists start in whatever state
# music is in, so the deploy changes nothing a visitor sees.
class AddArtistSiteParts < ActiveRecord::Migration[8.1]
  def up
    execute <<~SQL
      INSERT OR IGNORE INTO site_parts (slug, enabled, created_at, updated_at)
      SELECT slug, COALESCE((SELECT enabled FROM site_parts WHERE slug = 'music'), 1), CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
      FROM (SELECT 'thecyberpulse' AS slug UNION ALL SELECT 'xeraen')
    SQL
  end

  def down
    execute "DELETE FROM site_parts WHERE slug IN ('thecyberpulse', 'xeraen')"
  end
end
