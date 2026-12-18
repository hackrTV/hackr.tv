class RemoveVisibleFromWorldEventSettings < ActiveRecord::Migration[8.1]
  def change
    remove_column :world_event_settings, :visible, :boolean, default: false, null: false
  end
end
