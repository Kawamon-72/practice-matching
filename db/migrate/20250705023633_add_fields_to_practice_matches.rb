class AddFieldsToPracticeMatches < ActiveRecord::Migration[8.0]
  def change
    add_column :practice_matches, :address, :string
    add_column :practice_matches, :latitude, :float
    add_column :practice_matches, :longitude, :float
  end
end
