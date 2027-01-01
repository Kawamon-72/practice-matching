class AddTeamToDiaries < ActiveRecord::Migration[8.0]
  def change
    # team_id があるものは「チームの活動の投稿」（書いたのはチームの管理者・監督・コーチ）
    add_reference :diaries, :team, foreign_key: true
  end
end
