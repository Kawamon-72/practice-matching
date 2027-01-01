class TeamEventAttendance < ApplicationRecord
  STATUS_LABELS = { "attend" => "参加", "absent" => "不参加", "undecided" => "未定" }.freeze

  belongs_to :team_event
  belongs_to :user

  enum :status, { attend: 0, absent: 1, undecided: 2 }

  validates :user_id, uniqueness: { scope: :team_event_id }
  validates :comment, length: { maximum: 100 }

  def status_label
    STATUS_LABELS[status]
  end
end
