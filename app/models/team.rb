class Team < ApplicationRecord
  has_many :memberships, class_name: "TeamMembership", dependent: :destroy
  has_many :active_memberships, -> { active }, class_name: "TeamMembership"
  has_many :members, through: :active_memberships, source: :user
  has_many :events, class_name: "TeamEvent", dependent: :destroy
  has_many :announcements, class_name: "TeamAnnouncement", dependent: :destroy
  has_one :chat_room, dependent: :destroy
  has_many :practice_matches, dependent: :nullify
  has_many :user_practice_matches, dependent: :nullify
  has_many :notifications, dependent: :delete_all
  # 活動の投稿（中身は日記と同じ仕組み。いいね・リポストもできる）
  has_many :posts, class_name: "Diary", dependent: :destroy
  # チームの写真
  has_one_attached :image

  validate :image_rules

  validates :name, presence: true, length: { maximum: 50 }
  validates :sport, :location, length: { maximum: 50 }
  validates :introduction, length: { maximum: 1000 }

  def membership_for(user)
    return nil unless user

    memberships.find_by(user_id: user.id)
  end

  def member?(user)
    user.present? && memberships.active.exists?(user_id: user.id)
  end

  # 管理者だけ：メンバーの招待・承認・削除、チームの編集
  def admin?(user)
    user.present? && memberships.active.admin.exists?(user_id: user.id)
  end

  # 管理者と監督・コーチ：予定・お知らせの作成、チームでの練習試合の募集・応募
  def staff?(user)
    user.present? && memberships.active.where(role: %i[admin coach]).exists?(user_id: user.id)
  end

  def member_ids
    memberships.active.pluck(:user_id)
  end

  def staff_ids
    memberships.active.where(role: %i[admin coach]).pluck(:user_id)
  end

  # 予定を追加したとき：お知らせに載せ、メンバーに通知（通知は予定の通知1件だけ）
  def announce_new_event!(event, by:)
    body = ["日時：#{event.when_label}", ("場所：#{event.place}" if event.place.present?)].compact.join("\n")
    announcements.create!(title: "【予定追加】#{event.when_label} #{event.title}".truncate(50), body: body, user: by, team_event: event)
    notify_members!(action: "team_event", from: by, team_event: event)
  end

  def image_rules
    return unless image.attached?

    errors.add(:image, "は画像ファイルを選んでください") unless image.blob.content_type.to_s.start_with?("image/")
    errors.add(:image, "は10MBまでです") if image.blob.byte_size > 10.megabytes
  end

  def chat_room!
    chat_room || create_chat_room!
  end

  # メンバー全員に通知（自分以外）
  def notify_members!(action:, from:, **attrs)
    User.where(id: member_ids - [from.id]).find_each do |member|
      Notification.notify!(action: action, from: from, to: member, team: self, **attrs)
    end
  end
end
