require "test_helper"

class TeamMembershipTest < ActiveSupport::TestCase
  setup do
    @admin = create_user
    @team = create_team(admin: @admin)
  end

  test "同じ人は同じチームに2回入れない" do
    user = create_user
    add_member(@team, user)
    assert_not @team.memberships.new(user: user).valid?
  end

  test "参加したときより前の予定・お知らせは新着にならない" do
    @team.announcements.create!(user: @admin, title: "古いお知らせ", body: "本文")
    membership = add_member(@team, create_user, status: :invited)
    membership.active!
    assert_equal 0, membership.reload.unread_count
  end

  test "参加後の予定・お知らせは新着として数える（自分が作ったものは除く）" do
    user = create_user
    membership = add_member(@team, user)
    travel 1.minute do
      @team.events.create!(user: @admin, title: "練習", starts_on: Date.current + 1)
      @team.announcements.create!(user: @admin, title: "連絡", body: "本文")
      @team.announcements.create!(user: user, title: "自分の連絡", body: "本文")
    end
    assert_equal 2, membership.reload.unread_count
  end

  test "役割の表示名" do
    assert_equal "管理者", @team.memberships.first.role_label
  end
end
