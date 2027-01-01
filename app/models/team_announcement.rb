class TeamAnnouncement < ApplicationRecord
  belongs_to :team
  belongs_to :user
  belongs_to :team_event, optional: true
  has_many :notifications, dependent: :delete_all

  validates :title, presence: true, length: { maximum: 50 }
  validates :body, length: { maximum: 2000 }
end
