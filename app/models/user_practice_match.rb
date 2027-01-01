class UserPracticeMatch < ApplicationRecord
  belongs_to :user
  belongs_to :practice_match
  belongs_to :team, optional: true

  # 同じユーザーが同じ募集に重複して応募できないようにする
  validates :user_id, uniqueness: { scope: %i[practice_match_id team_id] }
end
