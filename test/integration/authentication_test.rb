require "test_helper"

class AuthenticationTest < ActionDispatch::IntegrationTest
  test "新規登録するとログインした状態になる" do
    assert_difference -> { User.count }, 1 do
      post users_path, params: { user: { email: "new@example.com", password: "password", password_confirmation: "password" } }
    end
    assert_redirected_to root_path
    # ログインできているので、プロフィール作成へ案内される
    get profile_path
    assert_redirected_to new_profile_path
  end

  test "パスワードが一致しないと登録できない" do
    assert_no_difference -> { User.count } do
      post users_path, params: { user: { email: "new@example.com", password: "password", password_confirmation: "different" } }
    end
    assert_response :unprocessable_entity
  end

  test "ログインとログアウト" do
    user = create_user
    log_in(user)
    delete logout_path
    assert_redirected_to root_path
    get profile_path
    assert_redirected_to login_path
  end

  test "パスワードが違うとログインできない" do
    user = create_user
    post login_path, params: { email: user.email, password: "wrong" }
    assert_response :unprocessable_entity
  end

  test "ログインが必要な画面はログイン画面へ移動する" do
    [diaries_path, new_practice_match_path, mine_practice_matches_path, teams_path, notifications_path, friendships_path].each do |path|
      get path
      assert_redirected_to login_path, "#{path} はログインが必要"
    end
  end

  test "ログインしていなくても見られる画面" do
    host = create_user
    match = create_match(host)
    [root_path, practice_match_path(match), login_path, new_user_path, new_password_reset_path, page_path("read"), page_path("policy")].each do |path|
      get path
      assert_response :success, "#{path} はログインなしで見られる"
    end
  end
end
