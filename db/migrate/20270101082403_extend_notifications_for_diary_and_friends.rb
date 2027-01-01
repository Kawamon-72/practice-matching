class ExtendNotificationsForDiaryAndFriends < ActiveRecord::Migration[8.0]
  # 練習試合の応募に加えて、友達申請・承認、日記へのいいね・リポストも通知する
  def change
    change_column_null :notifications, :practice_match_id, true
    add_reference :notifications, :diary, foreign_key: true, null: true
    change_column_default :notifications, :checked, from: nil, to: false
    add_index :notifications, [:visited_id, :checked]
  end
end
