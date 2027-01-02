ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

# テストで使うデータを作る小さな道具（fixtures の代わり）
module TestDataHelper
  PASSWORD = "password".freeze

  def create_user(name: nil, email: nil, locked: false)
    @user_seq = (@user_seq || 0) + 1
    email ||= "user#{@user_seq}-#{SecureRandom.hex(3)}@example.com"
    user = User.create!(email: email, password: PASSWORD, password_confirmation: PASSWORD)
    user.create_profile!(name: name || "ユーザー#{@user_seq}", location: "東京都", introduction: "よろしくお願いします。", is_locked: locked)
    user
  end

  def create_team(admin:, name: "テストチーム")
    team = Team.create!(name: name)
    team.memberships.create!(user: admin, role: :admin, status: :active)
    team
  end

  def add_member(team, user, role: :member, status: :active)
    team.memberships.create!(user: user, role: role, status: status)
  end

  def make_friends(a, b)
    Friendship.create!(requester: a, addressee: b, status: :accepted)
    [a, b].each { |u| u.instance_variable_set(:@friend_ids, nil) }
  end

  def create_diary(user, team: nil, is_public: true, content: "素振り100回")
    Diary.create!(user: user, team: team, practiced_on: Date.current, kind: :self_practice, content: content, is_public: is_public)
  end

  def create_match(user, team: nil, schedule: Date.current + 7)
    PracticeMatch.create!(user: user, team: team, schedule: schedule, place: "河川敷グラウンド")
  end
end

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    include TestDataHelper
  end
end

# 画面（リクエスト）のテスト用：ログインなど
class ActionDispatch::IntegrationTest
  def log_in(user)
    post login_path, params: { email: user.email, password: TestDataHelper::PASSWORD }
    assert_redirected_to root_path
  end

  def flash_message
    flash.to_h.values.join
  end
end
