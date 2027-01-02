require "test_helper"

class DiaryTest < ActiveSupport::TestCase
  setup do
    @owner = create_user(name: "書いた人")
    @other = create_user(name: "ほかの人")
  end

  test "公開の日記は誰でも見られる（ログインしていない人も）" do
    diary = create_diary(@owner, is_public: true)
    assert diary.viewable_by?(@other)
    assert diary.viewable_by?(nil)
  end

  test "非公開の日記は本人だけが見られる" do
    diary = create_diary(@owner, is_public: false)
    assert diary.viewable_by?(@owner)
    assert_not diary.viewable_by?(@other)
    assert_not diary.viewable_by?(nil)
  end

  test "鍵アカウントの公開日記は友達だけが見られる" do
    locked = create_user(locked: true)
    diary = create_diary(locked, is_public: true)
    assert_not diary.viewable_by?(@other)

    make_friends(locked, @other)
    assert diary.viewable_by?(@other)
  end

  test "編集できるのは書いた本人だけ" do
    diary = create_diary(@owner)
    assert diary.editable_by?(@owner)
    assert_not diary.editable_by?(@other)
    assert_not diary.editable_by?(nil)
  end

  test "いいね・リポストは他人の公開日記だけ" do
    assert create_diary(@owner, is_public: true).reactable_by?(@other)
    assert_not create_diary(@owner, is_public: true).reactable_by?(@owner)
    assert_not create_diary(@owner, is_public: false).reactable_by?(@other)
  end

  test "本文がないと保存できない" do
    diary = Diary.new(user: @owner, practiced_on: Date.current, content: "")
    assert_not diary.valid?
  end

  test "チームの投稿は管理者・監督・コーチだけができる" do
    team = create_team(admin: @owner)
    coach = create_user
    member = create_user
    add_member(team, coach, role: :coach)
    add_member(team, member)

    assert create_diary(coach, team: team).persisted?
    post = Diary.new(user: member, team: team, practiced_on: Date.current, content: "紅白戦")
    assert_not post.valid?
  end

  test "チームの非公開投稿はメンバーだけが見られ、編集はスタッフだけ" do
    team = create_team(admin: @owner)
    member = create_user
    add_member(team, member)
    post = create_diary(@owner, team: team, is_public: false)

    assert post.viewable_by?(member)
    assert_not post.viewable_by?(@other)
    assert post.editable_by?(@owner)
    assert_not post.editable_by?(member)
  end

  test "一覧に出る日記：公開・友達の鍵アカウント・所属チームの非公開投稿" do
    locked = create_user(locked: true)
    friend_locked = create_user(locked: true)
    make_friends(friend_locked, @other)
    team = create_team(admin: @owner)
    add_member(team, @other)
    other_team = create_team(admin: create_user, name: "よそのチーム")

    public_diary = create_diary(@owner, is_public: true)
    private_diary = create_diary(@owner, is_public: false)
    locked_diary = create_diary(locked, is_public: true)
    friend_diary = create_diary(friend_locked, is_public: true)
    my_team_private = create_diary(@owner, team: team, is_public: false)
    other_team_private = create_diary(other_team.memberships.first.user, team: other_team, is_public: false)

    visible = Diary.visible_to(@other).to_a
    assert_includes visible, public_diary
    assert_includes visible, friend_diary
    assert_includes visible, my_team_private
    assert_not_includes visible, private_diary
    assert_not_includes visible, locked_diary
    assert_not_includes visible, other_team_private
  end
end
