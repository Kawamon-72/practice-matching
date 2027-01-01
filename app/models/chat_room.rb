class ChatRoom < ApplicationRecord
  # 練習試合のチャット（practice_match あり）・チームのグループチャット（team あり）・友達同士のチャット（どちらもなし）
  belongs_to :practice_match, optional: true
  belongs_to :team, optional: true
  has_many :chat_messages, dependent: :destroy
  has_many :chat_room_users, dependent: :destroy
  has_many :users, through: :chat_room_users

  def friend_room?
    practice_match_id.nil? && team_id.nil?
  end

  def team_room?
    team_id.present?
  end

  # このチャットに入れる人
  def accessible_by?(user)
    if team_room?
      team.member?(user)
    elsif friend_room?
      member_ids = chat_room_users.pluck(:user_id)
      member_ids.include?(user.id) && (member_ids - [user.id]).all? { |id| user.friend_ids.include?(id) }
    else
      practice_match.participant?(user)
    end
  end

  def self.friend_room_for(a, b)
    ids = ChatRoomUser.joins(:chat_room).where(chat_rooms: { practice_match_id: nil, team_id: nil })
                      .where(user_id: [a.id, b.id]).group(:chat_room_id)
                      .having("COUNT(DISTINCT chat_room_users.user_id) = 2").pluck(:chat_room_id)
    find_by(id: ids.first)
  end
end
