require "test_helper"

class PracticeMatchTest < ActiveSupport::TestCase
  setup do
    @host = create_user(name: "募集した人")
  end

  test "表示名：個人の募集はその人、チームの募集はチーム名" do
    assert_equal "募集した人", create_match(@host).host_name
    team = create_team(admin: @host, name: "世田谷イーグルス")
    assert_equal "世田谷イーグルス", create_match(@host, team: team).host_name
  end

  test "関係者：募集した人・応募した人・両チームのスタッフ" do
    host_team = create_team(admin: @host)
    host_coach = create_user
    add_member(host_team, host_coach, role: :coach)
    host_member = create_user
    add_member(host_team, host_member)

    applicant = create_user
    applicant_team = create_team(admin: applicant, name: "相手チーム")
    match = create_match(@host, team: host_team)
    match.user_practice_matches.create!(user: applicant, team: applicant_team)

    assert match.participant?(@host)
    assert match.participant?(applicant)
    assert match.participant?(host_coach)
    assert_not match.participant?(host_member)
    assert_not match.participant?(create_user)
    assert_not match.participant?(nil)
  end
end
