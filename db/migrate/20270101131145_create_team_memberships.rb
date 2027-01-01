class CreateTeamMemberships < ActiveRecord::Migration[8.0]
  def change
    create_table :team_memberships do |t|
      t.references :team, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :role, null: false, default: 0   # member / coach / admin
      t.integer :status, null: false, default: 0 # active / invited / requested
      t.timestamps
    end
    add_index :team_memberships, %i[team_id user_id], unique: true
  end
end
