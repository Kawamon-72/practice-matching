class DiaryLike < ApplicationRecord
  belongs_to :user
  belongs_to :diary, counter_cache: false

  validates :user_id, uniqueness: { scope: :diary_id }

  # 日記を書いた人に通知（取り消したら通知も消す）
  after_create_commit { Notification.notify!(action: "like", from: user, to: diary.user, diary: diary) }
  after_destroy_commit { Notification.where(action: "like", visitor_id: user_id, diary_id: diary_id).delete_all }
end
