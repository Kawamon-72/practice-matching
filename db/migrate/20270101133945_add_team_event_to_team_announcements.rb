class AddTeamEventToTeamAnnouncements < ActiveRecord::Migration[8.0]
  def change
    # 予定の変更・中止を自動でお知らせしたときの、元の予定
    add_reference :team_announcements, :team_event, foreign_key: { on_delete: :nullify }
  end
end
