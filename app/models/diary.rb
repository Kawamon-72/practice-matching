class Diary < ApplicationRecord
  MAX_FILES = 10
  MAX_IMAGE_SIZE = 20.megabytes
  MAX_VIDEO_SIZE = 200.megabytes

  belongs_to :user
  # チームの活動の投稿のときだけ
  belongs_to :team, optional: true
  has_many_attached :media
  has_many :diary_likes, dependent: :destroy
  has_many :reposts, dependent: :destroy
  has_many :notifications, dependent: :delete_all

  enum :kind, { team_practice: 0, self_practice: 1 }

  validates :practiced_on, presence: true
  validate :team_author_is_staff, if: :team_post?
  validates :content, presence: true, length: { maximum: 2000 }
  validates :reflection, :next_action, length: { maximum: 2000 }
  validate :media_rules

  scope :published, -> { where(is_public: true) }
  scope :personal, -> { where(team_id: nil) }
  scope :team_posts, -> { where.not(team_id: nil) }
  scope :recent, -> { order(practiced_on: :desc, created_at: :desc) }

  def self.kind_label(kind)
    { "team_practice" => "チーム練習", "self_practice" => "自主練" }[kind.to_s]
  end

  def kind_label
    self.class.kind_label(kind)
  end

  def team_post?
    team_id.present?
  end

  # 編集・削除・公開設定の変更ができる人：個人の日記は本人、チームの投稿はそのチームの管理者・監督・コーチ
  def editable_by?(viewer)
    return false unless viewer
    return team.staff?(viewer) if team_post?

    viewer.id == user_id
  end

  # 見られる人
  #   個人の日記：本人／公開なら誰でも（鍵アカウントの場合は友達だけ）
  #   チームの投稿：公開なら誰でも／非公開ならチームのメンバーだけ
  def viewable_by?(viewer)
    return is_public? || team.member?(viewer) if team_post?
    return true if viewer && viewer.id == user_id
    return false unless is_public?
    return true unless user.locked?

    viewer.present? && viewer.friend_with?(user)
  end

  # いいね・リポストできるのは、公開日記で鍵アカウントでないときだけ（自分の日記は不可）
  def reactable_by?(viewer)
    return false unless viewer.present? && viewer.id != user_id && is_public?

    team_post? || !user.locked?
  end

  # 見る人ごとに、一覧に出してよい日記
  def self.visible_to(viewer)
    locked_user_ids = Profile.where(is_locked: true).select(:user_id)
    own = personal.published.where.not(user_id: locked_user_ids)
                  .or(personal.published.where(user_id: viewer.friend_ids))
                  .or(personal.where(user_id: viewer.id, is_public: true))
    team = team_posts.published.or(team_posts.where(team_id: viewer.teams.select(:id)))
    where(id: own.select(:id)).or(where(id: team.select(:id)))
  end

  private

  def team_author_is_staff
    errors.add(:base, "チームの投稿は管理者・監督・コーチだけができます") unless team&.staff?(user)
  end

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
