class TeamEventReview < ApplicationRecord
  belongs_to :team_event
  belongs_to :user

  validates :content, presence: true, length: { maximum: 2000 }
end
