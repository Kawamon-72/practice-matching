class RenamePracticeMatcheIdToPracticeMatchId < ActiveRecord::Migration[8.0]
  def change
    rename_column :practice_matches_prefectures, :practice_matche_id, :practice_match_id
  end
end
