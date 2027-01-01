class Notification < ApplicationRecord
  # action の種類
  #   match          : 練習試合への応募
  #   friend_request : 友達申請が届いた
  #   friend_accept  : 友達申請が承認された
  #   like           : 日記にいいねされた
  #   repost         : 日記をリポストされた
  #   team_invite       : チームに招待された
  #   team_request      : チームに参加申請が届いた（管理者あて）
  #   team_join         : 参加申請が承認された（申請した人あて）
  #   team_joined       : 招待した人がチームに参加した（管理者あて）
  #   team_event        : チームに予定が追加された
  #   team_announcement : チームのお知らせが投稿された
  TEAM_ACTIONS = %w[team_invite team_request team_join team_joined team_event team_announcement].freeze
  ACTIONS = (%w[match friend_request friend_accept like repost] + TEAM_ACTIONS).freeze

  belongs_to :visitor, class_name: "User"
  belongs_to :visited, class_name: "User"
  belongs_to :practice_match, optional: true
  belongs_to :diary, optional: true
  belongs_to :team, optional: true
  belongs_to :team_event, optional: true
  belongs_to :team_announcement, optional: true

  validates :action, inclusion: { in: ACTIONS }
  validates :practice_match_id, presence: true, if: -> { action == "match" }
  validates :diary_id, presence: true, if: -> { %w[like repost].include?(action) }
  validates :team_id, presence: true, if: -> { TEAM_ACTIONS.include?(action) }

  scope :unread_for, ->(user) { where(visited_id: user.id, checked: false) }

  # 自分あての通知と、自分が応募した記録
  scope :for_user, ->(user) { where(visited_id: user.id).or(where(visitor_id: user.id, action: "match")) }

  def self.notify!(action:, from:, to:, **attrs)
    return if from.id == to.id

    create!(action: action, visitor: from, visited: to, checked: false, **attrs)
  end
end
