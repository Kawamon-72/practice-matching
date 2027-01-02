require "test_helper"

class PracticeMatchesTest < ActionDispatch::IntegrationTest
  setup do
    @host = create_user(name: "募集した人")
    @applicant = create_user(name: "応募する人")
  end

  test "練習試合を募集できる" do
    log_in(@host)
    assert_difference -> { @host.own_practice_matches.count }, 1 do
      post practice_matches_path, params: { practice_match: { schedule: Date.current + 7, place: "河川敷グラウンド", remarks: "中学生チーム", prefecture_tag_name: "東京都" } }
    end
    assert_redirected_to root_path
    match = @host.own_practice_matches.last
    assert_equal ["東京都"], match.prefecture_tags.pluck(:name)
  end

  test "スタッフでないチームでは募集できない（個人の募集になる）" do
    team = create_team(admin: create_user)
    add_member(team, @host)
    log_in(@host)
    post practice_matches_path, params: { practice_match: { schedule: Date.current + 7, place: "球場", team_id: team.id } }
    assert_nil @host.own_practice_matches.last.team_id
  end

  test "ログインしていない人が他人の募集の編集画面を開くとログイン画面へ" do
    match = create_match(@host)
    get edit_practice_match_path(match)
    assert_redirected_to login_path
  end

  test "他人の募集は編集・削除できない" do
    match = create_match(@host)
    log_in(@applicant)
    patch practice_match_path(match), params: { practice_match: { place: "書き換え" } }
    assert_redirected_to practice_match_path(match)
    assert_equal "河川敷グラウンド", match.reload.place

    assert_no_difference -> { PracticeMatch.count } do
      delete practice_match_path(match)
    end
  end

  test "応募するとマッチングが成立し、募集した人に通知が届く" do
    match = create_match(@host)
    log_in(@applicant)
    assert_difference -> { match.user_practice_matches.count } => 1, -> { Notification.where(visited_id: @host.id, action: "match").count } => 1 do
      post practice_match_likes_path(match)
    end
    assert_redirected_to notifications_path
    assert match.participant?(@applicant)
  end

  test "同じ募集に2回は応募できない" do
    match = create_match(@host)
    log_in(@applicant)
    post practice_match_likes_path(match)
    assert_no_difference -> { match.user_practice_matches.count } do
      post practice_match_likes_path(match)
    end
  end

  test "自分の募集には応募できない" do
    match = create_match(@host)
    log_in(@host)
    assert_no_difference -> { UserPracticeMatch.count } do
      post practice_match_likes_path(match)
    end
  end

  test "チームどうしの試合が成立すると両チームの予定に試合が入る" do
    host_team = create_team(admin: @host, name: "ホーム")
    away_team = create_team(admin: @applicant, name: "アウェイ")
    match = create_match(@host, team: host_team)
    log_in(@applicant)
    post practice_match_likes_path(match), params: { team_id: away_team.id }
    assert_equal 1, host_team.events.game.count
    assert_equal 1, away_team.events.game.count
  end
end
