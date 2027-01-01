class AddSeenAtToTeamMemberships < ActiveRecord::Migration[8.0]
  def change
    # 予定・お知らせを最後に見た時刻（これより新しいものに印をつける）
    add_column :team_memberships, :events_seen_at, :datetime, null: false, default: -> { "CURRENT_TIMESTAMP" }
    add_column :team_memberships, :announcements_seen_at, :datetime, null: false, default: -> { "CURRENT_TIMESTAMP" }
  end
end
