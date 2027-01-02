require "application_system_test_case"

# ブラウザを実際に動かして、主な流れが画面上でできるかを確かめる
class MainFlowsTest < ApplicationSystemTestCase
  setup do
    @user = create_user(name: "テスト太郎")
  end

  def log_in_via_form(user)
    visit login_path
    fill_in "email", with: user.email
    fill_in "password", with: TestDataHelper::PASSWORD
    click_button "ログイン"
    assert_text "ログインしました。"
  end

  test "ログインして日記を書き、詳細画面で確認できる" do
    log_in_via_form(@user)
    visit new_diary_path
    fill_in "diary_content", with: "ブラウザから書いた日記です"
    click_button "日記を投稿する"

    assert_text "日記を投稿しました。"
    assert_text "ブラウザから書いた日記です"
  end

  test "ログインしていなくても募集の一覧から詳細へ移動できる" do
    host = create_user(name: "募集した人")
    match = create_match(host)
    visit root_path
    find("[data-href='#{practice_match_path(match)}']").click

    assert_current_path practice_match_path(match)
    assert_text "河川敷グラウンド"
  end
end
