class AddTeamToMatchesAndChats < ActiveRecord::Migration[8.0]
  def change
    # チームとしての募集・応募
    add_reference :practice_matches, :team, foreign_key: true
    add_reference :user_practice_matches, :team, foreign_key: true
    # チームのグループチャット
    add_reference :chat_rooms, :team, foreign_key: true, index: { unique: true }
    # チーム関連の通知
    add_reference :notifications, :team, foreign_key: true
    add_reference :notifications, :team_event, foreign_key: true
    add_reference :notifications, :team_announcement, foreign_key: true
  end
end
