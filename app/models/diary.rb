class Diary < ApplicationRecord
  MAX_FILES = 10
  MAX_IMAGE_SIZE = 20.megabytes
  MAX_VIDEO_SIZE = 200.megabytes

  belongs_to :user
  has_many_attached :media
  has_many :diary_likes, dependent: :destroy
  has_many :reposts, dependent: :destroy
  has_many :notifications, dependent: :delete_all

  enum :kind, { team_practice: 0, self_practice: 1 }

  validates :practiced_on, presence: true
  validates :content, presence: true, length: { maximum: 2000 }
  validates :reflection, :next_action, length: { maximum: 2000 }
  validate :media_rules

  scope :published, -> { where(is_public: true) }
  scope :recent, -> { order(practiced_on: :desc, created_at: :desc) }

  def self.kind_label(kind)
    { "team_practice" => "チーム練習", "self_practice" => "自主練" }[kind.to_s]
  end

  def kind_label
    self.class.kind_label(kind)
  end

  # 見られる人：本人／公開日記なら誰でも（鍵アカウントの場合は友達だけ）
  def viewable_by?(viewer)
    return true if viewer && viewer.id == user_id
    return false unless is_public?
    return true unless user.locked?

    viewer.present? && viewer.friend_with?(user)
  end

  # いいね・リポストできるのは、公開日記で鍵アカウントでないときだけ（自分の日記は不可）
  def reactable_by?(viewer)
    viewer.present? && viewer.id != user_id && is_public? && !user.locked?
  end

  # 見る人ごとに、一覧に出してよい日記
  def self.visible_to(viewer)
    locked_user_ids = Profile.where(is_locked: true).select(:user_id)
    published.where.not(user_id: locked_user_ids)
             .or(published.where(user_id: viewer.friend_ids))
             .or(where(user_id: viewer.id, is_public: true))
  end

  private

  def media_rules
    return unless media.attached?

    errors.add(:base, "写真・動画は#{MAX_FILES}件までです") if media.size > MAX_FILES
    media.each do |file|
      type = file.blob.content_type.to_s
      if type.start_with?("image/")
        errors.add(:base, "写真は1枚#{MAX_IMAGE_SIZE / 1.megabyte}MBまでです（#{file.filename}）") if file.blob.byte_size > MAX_IMAGE_SIZE
      elsif type.start_with?("video/")
        errors.add(:base, "動画は1本#{MAX_VIDEO_SIZE / 1.megabyte}MBまでです（#{file.filename}）") if file.blob.byte_size > MAX_VIDEO_SIZE
      else
        errors.add(:base, "写真か動画のファイルを選んでください（#{file.filename}）")
      end
    end
  end
end
