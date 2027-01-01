class RenamePracticeMatcheIdToPracticeMatchIdInPracticeMatchesCities < ActiveRecord::Migration[8.0]
  def change
    rename_column :practice_matches_cities, :practice_matche_id, :practice_match_id
  end
end
