class CreateTeamAnnouncements < ActiveRecord::Migration[8.0]
  def change
    create_table :team_announcements do |t|
      t.references :team, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :body
      t.timestamps
    end
  end
end
