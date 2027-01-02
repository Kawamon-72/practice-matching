require "test_helper"

class TeamEventTest < ActiveSupport::TestCase
  setup do
    @admin = create_user
    @team = create_team(admin: @admin)
    @event = @team.events.create!(user: @admin, title: "日曜練習", starts_on: Date.new(2027, 1, 10),
                                  start_time: "09:00", kind: :practice, place: "砧公園")
  end

  test "日時の表示" do
    assert_equal "1/10（日） 9:00", @event.when_label
  end

  test "タイトルと日付は必須" do
    assert_not @team.events.new(user: @admin, title: "", starts_on: nil).valid?
  end

  test "変更した項目だけをお知らせ用の文章にする" do
    @event.update!(start_time: "10:00", place: "二子玉川")
    lines = @event.change_lines
    assert_includes lines, "日時：1/10（日） 9:00 → 1/10（日） 10:00"
    assert_includes lines, "場所：砧公園 → 二子玉川"
    assert_equal 2, lines.size
  end

  test "何も変えなければ文章はない" do
    @event.update!(title: "日曜練習")
    assert_empty @event.change_lines
  end

  test "過去の予定かどうか" do
    assert @team.events.new(starts_on: Date.current - 1).past?
    assert_not @team.events.new(starts_on: Date.current).past?
  end
end
