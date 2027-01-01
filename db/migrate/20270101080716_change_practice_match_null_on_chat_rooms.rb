class ChangePracticeMatchNullOnChatRooms < ActiveRecord::Migration[8.0]
  # 友達同士のチャットは練習試合に紐づかないので空でもよくする
  def change
    change_column_null :chat_rooms, :practice_match_id, true
  end
end
