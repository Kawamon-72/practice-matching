class AddIsLockedToProfiles < ActiveRecord::Migration[8.0]
  def change
    add_column :profiles, :is_locked, :boolean, null: false, default: false
  end
end
