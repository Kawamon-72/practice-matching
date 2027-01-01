class Goal < ApplicationRecord
  belongs_to :user

  # big: 大きな目標 / skill: できるようになりたいこと / monthly: 月ごとの目標
  enum :kind, { big: 0, skill: 1, monthly: 2 }

  validates :title, presence: true, length: { maximum: 100 }
  validates :target_month, presence: true, if: :monthly?

  before_validation { self.target_month = target_month&.beginning_of_month }
end
