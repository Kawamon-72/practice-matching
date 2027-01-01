class CreateTeamEvents < ActiveRecord::Migration[8.0]
  def change
    create_table :team_events do |t|
      t.references :team, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.references :practice_match, foreign_key: true
      t.integer :kind, null: false, default: 0 # practice / game / other
      t.string :title, null: false
      t.date :starts_on, null: false
      t.time :start_time
      t.string :place
      t.text :note
      t.timestamps
    end
    add_index :team_events, %i[team_id starts_on]
  end
end
