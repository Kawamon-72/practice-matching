class CreateDiaryLikes < ActiveRecord::Migration[8.0]
  def change
    create_table :diary_likes do |t|
      t.references :user, null: false, foreign_key: true
      t.references :diary, null: false, foreign_key: true

      t.timestamps
    end
    add_index :diary_likes, [:user_id, :diary_id], unique: true
  end
end
