class TeamMembership < ApplicationRecord
  ROLE_LABELS = { "admin" => "管理者", "coach" => "監督・コーチ", "member" => "メンバー" }.freeze

  belongs_to :team
  belongs_to :user

  # active: 参加中 / invited: 招待中（本人の返事待ち） / requested: 参加申請中（管理者の承認待ち）
  enum :status, { active: 0, invited: 1, requested: 2 }
  enum :role, { member: 0, coach: 1, admin: 2 }

  validates :user_id, uniqueness: { scope: :team_id }

  # 招待・申請を取り消したり断ったりしたら、その通知も消す
  after_destroy_commit do
    Notification.where(team_id: team_id, action: %w[team_invite team_request])
                .where("visitor_id = :u OR visited_id = :u", u: user_id).delete_all
  end

  # まだ見ていない予定・お知らせ（自分が作ったものは除く）
  def unread_events_count
    @unread_events_count ||= team.events.where(created_at: events_seen_at..).where.not(user_id: user_id).count
  end

  def unread_announcements_count
    @unread_announcements_count ||= team.announcements.where(created_at: announcements_seen_at..).where.not(user_id: user_id).count
  end

  def unread_count
    unread_events_count + unread_announcements_count
  end

  # 参加した時点より前のものは「新着」にしない
  before_save -> { self.events_seen_at = self.announcements_seen_at = Time.current }, if: -> { status_changed? && active? }

  def role_label
    ROLE_LABELS[role]
  end
end
