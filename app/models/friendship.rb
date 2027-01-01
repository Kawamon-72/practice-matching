class Friendship < ApplicationRecord
  belongs_to :requester, class_name: "User"
  belongs_to :addressee, class_name: "User"

  # pending: 申請中 / accepted: 友達
  enum :status, { pending: 0, accepted: 1 }

  validates :requester_id, uniqueness: { scope: :addressee_id }
  validate :not_self
  validate :not_reverse_duplicate, on: :create

  # 申請が届いたら相手に、承認されたら申請した人に通知
  after_create_commit :notify_request, if: :pending?
  after_update_commit :notify_accept, if: -> { saved_change_to_status? && accepted? }
  # 取り消し・断ったときは、申請の通知も消す
  after_destroy_commit do
    Notification.where(action: "friend_request", visitor_id: requester_id, visited_id: addressee_id).delete_all
  end

  scope :involving, ->(user) { where(requester_id: user.id).or(where(addressee_id: user.id)) }

  def self.between(a, b)
    where(requester_id: a.id, addressee_id: b.id).or(where(requester_id: b.id, addressee_id: a.id)).first
  end

  def other_user(user)
    requester_id == user.id ? addressee : requester
  end

  private

  def notify_request
    Notification.notify!(action: "friend_request", from: requester, to: addressee)
  end

  def notify_accept
    Notification.notify!(action: "friend_accept", from: addressee, to: requester)
  end

  def not_self
    errors.add(:base, "自分には申請できません") if requester_id == addressee_id
  end

  def not_reverse_duplicate
    return unless Friendship.exists?(requester_id: addressee_id, addressee_id: requester_id)

    errors.add(:base, "すでに申請があります")
  end
end
