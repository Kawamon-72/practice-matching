class CreateTeamEventReviews < ActiveRecord::Migration[8.0]
  def change
    create_table :team_event_reviews do |t|
      t.references :team_event, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :content, null: false
      t.timestamps
    end
  end
end
