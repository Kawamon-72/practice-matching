class Notification < ApplicationRecord
  # action の種類
  #   match          : 練習試合への応募
  #   friend_request : 友達申請が届いた
  #   friend_accept  : 友達申請が承認された
  #   like           : 日記にいいねされた
  #   repost         : 日記をリポストされた
  ACTIONS = %w[match friend_request friend_accept like repost].freeze

  belongs_to :visitor, class_name: "User"
  belongs_to :visited, class_name: "User"
  belongs_to :practice_match, optional: true
  belongs_to :diary, optional: true

  validates :action, inclusion: { in: ACTIONS }
  validates :practice_match_id, presence: true, if: -> { action == "match" }
  validates :diary_id, presence: true, if: -> { %w[like repost].include?(action) }

  scope :unread_for, ->(user) { where(visited_id: user.id, checked: false) }

  # 自分あての通知と、自分が応募した記録
  scope :for_user, ->(user) { where(visited_id: user.id).or(where(visitor_id: user.id, action: "match")) }

  def self.notify!(action:, from:, to:, **attrs)
    return if from.id == to.id

    create!(action: action, visitor: from, visited: to, checked: false, **attrs)
  end
end
