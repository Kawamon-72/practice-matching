class ChatMessage < ApplicationRecord
  belongs_to :user
  belongs_to :chat_room, touch: true

  after_create_commit do
    broadcast_append_to "chat_room_#{chat_room.id}_messages", target: "messages"
  end
end
