class ChatRoomsController < ApplicationController
  before_action :set_chat_room, only: %i[show]

  def index
    # マッチングした練習試合のチャット（自分の募集／応募した募集）
    staff_team_ids = current_user.staff_teams.pluck(:id)
    match_ids = PracticeMatch.where(user_id: current_user.id).pluck(:id) +
                current_user.user_practice_matches.pluck(:practice_match_id) +
                PracticeMatch.where(team_id: staff_team_ids).pluck(:id) +
                UserPracticeMatch.where(team_id: staff_team_ids).pluck(:practice_match_id)
    @match_rooms = ChatRoom.where(practice_match_id: match_ids.uniq)
                           .includes(practice_match: [:team, { user: :profile }]).order(updated_at: :desc)
    # チームのグループチャット（所属チームの分。まだなければ作る）
    @team_rooms = current_user.teams.order(:name).map(&:chat_room!)
    # 友達とのチャット
    @friend_rooms = current_user.chat_rooms.where(practice_match_id: nil)
                                .includes(users: :profile).order(updated_at: :desc)
                                .select { |room| room.accessible_by?(current_user) }
  end

  # マッチングした練習試合のチャットを開く
  def find_or_create
    practice_match = PracticeMatch.find(params[:practice_match_id])
    unless practice_match.participant?(current_user)
      return redirect_to(chat_rooms_path, alert: "マッチングした相手とだけチャットできます。")
    end

    @chat_room = ChatRoom.find_or_create_by(practice_match: practice_match)
    redirect_to chat_room_path(@chat_room)
  end

  # 友達とのチャットを開く（なければ作る）
  def with_friend
    friend = User.find(params[:user_id])
    return redirect_to(user_path(friend), alert: "友達になるとチャットできます。") unless current_user.friend_with?(friend)

    room = ChatRoom.friend_room_for(current_user, friend)
    room ||= ChatRoom.transaction do
      ChatRoom.create!.tap { |r| r.chat_room_users.create!([{ user: current_user }, { user: friend }]) }
    end
    redirect_to chat_room_path(room)
  end

  def show
    @chat_messages = @chat_room.chat_messages.includes(:user).order(created_at: :asc)
    @chat_message = ChatMessage.new
    @current_user_id = current_user.id
  end

  private

  def set_chat_room
    @chat_room = ChatRoom.find(params[:id])
    return if @chat_room.accessible_by?(current_user)

    redirect_to chat_rooms_path, alert: "このチャットには参加できません。"
  end
end
