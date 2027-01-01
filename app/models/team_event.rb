class TeamEvent < ApplicationRecord
  KIND_LABELS = { "practice" => "練習", "game" => "試合", "other" => "その他" }.freeze

  belongs_to :team
  belongs_to :user
  belongs_to :practice_match, optional: true
  has_many :attendances, class_name: "TeamEventAttendance", dependent: :destroy
  has_many :reviews, class_name: "TeamEventReview", dependent: :destroy
  has_many :notifications, dependent: :delete_all
  has_many :announcements, class_name: "TeamAnnouncement", dependent: :nullify

  WATCHED = %w[kind title starts_on start_time place note].freeze

  enum :kind, { practice: 0, game: 1, other: 2 }

  validates :title, presence: true, length: { maximum: 50 }
  validates :starts_on, presence: true
  validates :place, length: { maximum: 100 }
  validates :note, length: { maximum: 2000 }

  scope :upcoming, -> { where(starts_on: Date.current..).order(:starts_on, :start_time) }
  scope :past, -> { where(starts_on: ...Date.current).order(starts_on: :desc, start_time: :desc) }

  def kind_label
    KIND_LABELS[kind]
  end

  def past?
    starts_on < Date.current
  end

  # 「1/9（土） 9:00」の形
  def when_label(date = starts_on, time = start_time)
    return "未定" unless date

    "#{date.month}/#{date.day}（#{PracticeMatchesHelper::WDAYS[date.wday]}）#{" #{time.strftime('%-H:%M')}" if time}"
  end

  # 保存した変更を、お知らせ用の文章にする（変わった項目だけ）
  def change_lines
    changes = saved_changes.slice(*WATCHED)
    lines = []
    if changes.key?("starts_on") || changes.key?("start_time")
      old_on = changes.dig("starts_on", 0) || starts_on
      old_time = changes.key?("start_time") ? changes.dig("start_time", 0) : start_time
      lines << "日時：#{when_label(old_on, old_time)} → #{when_label}"
    end
    lines << "種類：#{KIND_LABELS[changes['kind'][0]]} → #{kind_label}" if changes.key?("kind")
    lines << "タイトル：#{changes['title'][0]} → #{title}" if changes.key?("title")
    lines << "場所：#{changes['place'][0].presence || '未定'} → #{place.presence || '未定'}" if changes.key?("place")
    lines << "メモが変わりました" if changes.key?("note")
    lines
  end

  def attendance_for(user)
    attendances.find { |a| a.user_id == user.id }
  end
end
