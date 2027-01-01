class User < ApplicationRecord
  has_one :profile, dependent: :destroy
  has_many :own_practice_matches, class_name: 'PracticeMatch'
  has_many :likes
  has_many :liked_practice_matches, through: :likes, source: :practice_match
  has_many :user_practice_matches
  has_many :joined_practice_matches, through: :user_practice_matches, source: :practice_match
  has_many :active_notifications, class_name: 'Notification', foreign_key: 'visitor_id', dependent: :destroy
  has_many :passive_notifications, class_name: 'Notification', foreign_key: 'visited_id', dependent: :destroy
  has_many :notification_practice_matches, through: :notifications, source: :practice_match
  has_many :likes, foreign_key: :user_id
  has_many :liked_users, through: :likes, source: :liked_user
  has_many :reverse_likes, class_name: 'Like', foreign_key: :liked_user_id
  has_many :liking_users, through: :reverse_likes, source: :user
  has_many :chat_room_users
  has_many :chat_rooms, through: :chat_room_users
  has_many :chat_messages
  has_many :authentications, dependent: :destroy
  has_many :diaries, dependent: :destroy
  has_many :goals, dependent: :destroy
  has_many :workout_todos, dependent: :destroy
  has_many :diary_likes, dependent: :destroy
  has_many :reposts, dependent: :destroy

  def unread_notifications_count
    @unread_notifications_count ||= Notification.unread_for(self).count
  end
  has_many :sent_friendships, class_name: "Friendship", foreign_key: :requester_id, dependent: :destroy
  has_many :received_friendships, class_name: "Friendship", foreign_key: :addressee_id, dependent: :destroy
  accepts_nested_attributes_for :authentications

  authenticates_with_sorcery!

  validates :password, presence: true, length: { minimum: 3 }, if: -> { new_record? || changes[:crypted_password] }
  validates :password, confirmation: true, if: -> { new_record? || changes[:crypted_password] }
  validates :password_confirmation, presence: true, if: -> { new_record? || changes[:crypted_password] }
  validates :email, presence: true, uniqueness: true
  validates :reset_password_token, uniqueness: true, allow_nil: true

  # ---- 友達 ----
  def friend_ids
    @friend_ids ||= Friendship.accepted.involving(self).pluck(:requester_id, :addressee_id).flatten.uniq - [id]
  end

  def friends
    User.where(id: friend_ids)
  end

  def friend_with?(other)
    other.present? && friend_ids.include?(other.id)
  end

  def friendship_with(other)
    Friendship.between(self, other)
  end

  def incoming_friend_requests
    received_friendships.pending
  end

  # 鍵アカウントかどうか
  def locked?
    profile&.is_locked? || false
  end

  def display_name
    profile&.name.presence || "名前未設定"
  end

  def self.ransackable_attributes(auth_object = nil)
    ["id", "email", "created_at", "updated_at"] # 必要なものだけ許可。crypted_passwordなどは含めない
  end

  def self.ransackable_associations(auth_object = nil)
    ["profile"]
  end
end
