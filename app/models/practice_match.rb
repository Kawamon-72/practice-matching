class PracticeMatch < ApplicationRecord
  belongs_to :user
  belongs_to :team, optional: true
  has_one :profile, through: :user
  has_one :chat_room, dependent: :destroy
  has_many :team_events, dependent: :nullify
  has_many :practice_matches_prefectures, dependent: :destroy
  has_many :prefecture_tags, through: :practice_matches_prefectures
  has_many :likes, dependent: :destroy
  has_many :users, through: :likes
  has_many :user_practice_matches, dependent: :destroy
  has_many :users, through: :user_practice_matches
  has_many :practice_matches_cities, dependent: :destroy
  has_many :city_tags, through: :practice_matches_cities
  has_many :notification_users, through: :notifications, source: :user
  has_many :notifications, dependent: :destroy
  has_many :profile_sports_tags, through: :profile, source: :sports_tags
  has_many :profile_genre_generation_tags, through: :profile, source: :genre_generation_tags

  validates :user, presence: true

  # 表示名：チームの募集ならチーム名、個人ならその人の名前
  def host_name
    team&.name || user&.display_name
  end

  # この募集の関係者（募集した人・応募した人、チームの管理者・監督）
  def participant?(viewer)
    return false unless viewer
    return true if user_id == viewer.id || user_practice_matches.exists?(user_id: viewer.id)

    team_ids = [team_id, *user_practice_matches.pluck(:team_id)].compact
    team_ids.any? && TeamMembership.active.where(role: %i[admin coach], team_id: team_ids, user_id: viewer.id).exists?
  end

  attr_accessor :prefecture_tag_name, :city_tag_name
  def self.ransackable_attributes(auth_object = nil)
    ["schedule", "sports", "genre_generation"]
  end
  
  def self.ransackable_associations(auth_object = nil)
    ["prefecture_tags", "city_tags", "user", "profile", "profile_sports_tags", "profile_genre_generation_tags"]
  end
end
