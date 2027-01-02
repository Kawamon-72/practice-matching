require "test_helper"

class TeamTest < ActiveSupport::TestCase
  setup do
    @admin = create_user
    @coach = create_user
    @member = create_user
    @outsider = create_user
    @team = create_team(admin: @admin)
    add_member(@team, @coach, role: :coach)
    add_member(@team, @member)
  end

  test "役割ごとの権限" do
    assert @team.admin?(@admin)
    assert_not @team.admin?(@coach)

    assert @team.staff?(@admin)
    assert @team.staff?(@coach)
    assert_not @team.staff?(@member)

    assert @team.member?(@member)
    assert_not @team.member?(@outsider)
    assert_not @team.member?(nil)
  end

  test "招待中・申請中の人はまだメンバーではない" do
    invited = create_user
    add_member(@team, invited, status: :invited)
    assert_not @team.member?(invited)
    assert_not_includes @team.members, invited
  end

  test "名前は必須で50文字まで" do
    assert_not Team.new(name: "").valid?
    assert_not Team.new(name: "あ" * 51).valid?
    assert Team.new(name: "あ" * 50).valid?
  end

  test "予定を追加すると【予定追加】のお知らせができ、作った人以外に通知される" do
    event = @team.events.create!(user: @admin, title: "日曜練習", starts_on: Date.new(2027, 1, 10), kind: :practice, place: "砧公園")

    assert_difference -> { @team.announcements.count } => 1, -> { Notification.where(action: "team_event").count } => 2 do
      @team.announce_new_event!(event, by: @admin)
    end
    announcement = @team.announcements.last
    assert_match "【予定追加】", announcement.title
    assert_match "砧公園", announcement.body
    assert_equal event, announcement.team_event
    assert_equal [@coach.id, @member.id].sort, Notification.where(action: "team_event").pluck(:visited_id).sort
  end

  test "ユーザーのスタッフとしてのチーム一覧" do
    assert_includes @coach.staff_teams, @team
    assert_not_includes @member.staff_teams, @team
  end
end
