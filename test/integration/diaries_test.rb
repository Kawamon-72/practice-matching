require "test_helper"

class DiariesTest < ActionDispatch::IntegrationTest
  setup do
    @owner = create_user(name: "書いた人")
    @other = create_user(name: "ほかの人")
  end

  test "日記を書ける" do
    log_in(@owner)
    assert_difference -> { @owner.diaries.count }, 1 do
      post diaries_path, params: { diary: { practiced_on: Date.current, kind: "self_practice", content: "ティーバッティング", is_public: "1" } }
    end
    assert_redirected_to diary_path(@owner.diaries.last)
  end

  test "公開の日記はログインしていなくても見られる" do
    diary = create_diary(@owner, is_public: true, content: "公開の日記です")
    get diary_path(diary)
    assert_response :success
    assert_match "公開の日記です", response.body
  end

  test "非公開の日記は他人には見えない" do
    diary = create_diary(@owner, is_public: false)
    get diary_path(diary)
    assert_redirected_to login_path

    log_in(@other)
    get diary_path(diary)
    assert_redirected_to diaries_path
  end

  test "公開・非公開の切り替えは本人だけができる" do
    diary = create_diary(@owner, is_public: true)
    log_in(@other)
    patch visibility_diary_path(diary)
    assert diary.reload.is_public?

    delete logout_path
    log_in(@owner)
    patch visibility_diary_path(diary)
    assert_not diary.reload.is_public?
  end

  test "他人の日記は削除できない" do
    diary = create_diary(@owner)
    log_in(@other)
    assert_no_difference -> { Diary.count } do
      delete diary_path(diary)
    end
  end

  test "日記の一覧・自分の日記・ユーザーのページが表示できる" do
    create_diary(@owner, content: "一覧に出る日記")
    log_in(@other)
    get diaries_path
    assert_response :success
    assert_match "一覧に出る日記", response.body
    get mine_diaries_path
    assert_response :success
    get user_path(@owner)
    assert_response :success
  end
end
