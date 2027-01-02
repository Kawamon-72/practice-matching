require "test_helper"

class TeamsTest < ActionDispatch::IntegrationTest
  setup do
    @admin = create_user(name: "管理者")
    @friend = create_user(name: "友達")
    @outsider = create_user(name: "部外者")
  end

  test "チームを作ると作った人が管理者になる" do
    log_in(@admin)
    assert_difference -> { Team.count }, 1 do
      post teams_path, params: { team: { name: "世田谷イーグルス", sport: "野球", location: "世田谷区" } }
    end
    team = Team.last
    assert_redirected_to team_path(team)
    assert team.admin?(@admin)
  end

  test "招待して、招待された人が参加する" do
    team = create_team(admin: @admin)
    log_in(@admin)
    post team_memberships_path(team), params: { user_id: @friend.id }
    membership = team.memberships.find_by(user: @friend)
    assert membership.invited?
    assert Notification.exists?(action: "team_invite", visited_id: @friend.id)

    delete logout_path
    log_in(@friend)
    patch team_membership_path(team, membership)
    assert_redirected_to team_path(team)
    assert team.member?(@friend)
  end

  test "参加申請を管理者が承認する" do
    team = create_team(admin: @admin)
    log_in(@outsider)
    post team_memberships_path(team)
    membership = team.memberships.find_by(user: @outsider)
    assert membership.requested?
    assert Notification.exists?(action: "team_request", visited_id: @admin.id)

    delete logout_path
    log_in(@admin)
    patch team_membership_path(team, membership)
    assert team.member?(@outsider)
  end

  test "最後の管理者はチームを抜けられない" do
    team = create_team(admin: @admin)
    log_in(@admin)
    delete team_membership_path(team, team.memberships.find_by(user: @admin))
    assert team.admin?(@admin)
  end

  test "管理者でない人はメンバーを招待できない" do
    team = create_team(admin: @admin)
    add_member(team, @friend)
    log_in(@friend)
    assert_no_difference -> { team.memberships.count } do
      post team_memberships_path(team), params: { user_id: @outsider.id }
    end
  end

  test "予定を追加するとお知らせに載り、変更すると【予定変更】が載る" do
    team = create_team(admin: @admin)
    add_member(team, @friend)
    log_in(@admin)
    post team_events_path(team), params: { team_event: { kind: "practice", title: "日曜練習", starts_on: Date.current + 3, start_time: "09:00", place: "砧公園" } }
    event = team.events.last
    assert_redirected_to team_event_path(team, event)
    assert_match "【予定追加】", team.announcements.last.title

    patch team_event_path(team, event), params: { team_event: { place: "二子玉川" } }
    assert_match "【予定変更】", team.announcements.order(:id).last.title
    assert_match "砧公園 → 二子玉川", team.announcements.order(:id).last.body
  end

  test "メンバーは予定を作れない" do
    team = create_team(admin: @admin)
    add_member(team, @friend)
    log_in(@friend)
    assert_no_difference -> { team.events.count } do
      post team_events_path(team), params: { team_event: { title: "勝手な予定", starts_on: Date.current } }
    end
  end

  test "メンバーでない人は予定を見られない" do
    team = create_team(admin: @admin)
    event = team.events.create!(user: @admin, title: "練習", starts_on: Date.current)
    log_in(@outsider)
    get team_event_path(team, event)
    assert_redirected_to team_path(team)
  end

  test "メンバーは出欠を登録できる" do
    team = create_team(admin: @admin)
    add_member(team, @friend)
    event = team.events.create!(user: @admin, title: "練習", starts_on: Date.current + 1)
    log_in(@friend)
    patch team_event_attendance_path(team, event), params: { team_event_attendance: { status: "attend" } }
    assert_equal 1, event.attendances.where(user: @friend).count
  end

  test "スタッフは活動を投稿でき、メンバーはできない" do
    team = create_team(admin: @admin)
    add_member(team, @friend)
    log_in(@admin)
    assert_difference -> { team.posts.count }, 1 do
      post team_posts_path(team), params: { diary: { practiced_on: Date.current, content: "紅白戦をしました", is_public: "1" } }
    end

    delete logout_path
    log_in(@friend)
    assert_no_difference -> { team.posts.count } do
      post team_posts_path(team), params: { diary: { practiced_on: Date.current, content: "メンバーの投稿" } }
    end
  end

  test "チームの各画面が表示できる" do
    team = create_team(admin: @admin)
    event = team.events.create!(user: @admin, title: "練習", starts_on: Date.current + 1)
    log_in(@admin)
    [teams_path, team_path(team), members_team_path(team), reviews_team_path(team),
     team_announcements_path(team), team_posts_path(team), team_event_path(team, event), new_team_event_path(team)].each do |path|
      get path
      assert_response :success, path
    end
  end
end
