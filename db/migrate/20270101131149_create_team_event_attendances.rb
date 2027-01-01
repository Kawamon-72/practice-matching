class CreateTeamEventAttendances < ActiveRecord::Migration[8.0]
  def change
    create_table :team_event_attendances do |t|
      t.references :team_event, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :status, null: false, default: 0 # attend / absent / undecided
      t.string :comment
      t.timestamps
    end
    add_index :team_event_attendances, %i[team_event_id user_id], unique: true
  end
end
