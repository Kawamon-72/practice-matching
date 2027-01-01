class CreateReposts < ActiveRecord::Migration[8.0]
  def change
    create_table :reposts do |t|
      t.references :user, null: false, foreign_key: true
      t.references :diary, null: false, foreign_key: true

      t.timestamps
    end
    add_index :reposts, [:user_id, :diary_id], unique: true
  end
end
