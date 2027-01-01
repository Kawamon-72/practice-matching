class UserPracticeMatch < ApplicationRecord
  belongs_to :user
  belongs_to :practice_match

  # 同じユーザーが同じ募集に重複して応募できないようにする
  validates :user_id, uniqueness: { scope: :practice_match_id }
end
