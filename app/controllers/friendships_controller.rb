class FriendshipsController < ApplicationController
  # 友達一覧と届いた申請
  def index
    @requests = current_user.incoming_friend_requests.includes(requester: :profile).order(created_at: :desc)
    @sent = current_user.sent_friendships.pending.includes(addressee: :profile).order(created_at: :desc)
    @friends = current_user.friends.includes(:profile).sort_by { |u| u.display_name }
  end

  # 友達申請
  def create
    other = User.find(params[:user_id])
    existing = current_user.friendship_with(other)
    if existing&.pending? && existing.addressee_id == current_user.id
      # 相手からも申請が来ていたら、そのまま友達になる
      existing.accepted!
      return redirect_back_or(other, success: "#{other.display_name}さんと友達になりました。")
    end

    friendship = current_user.sent_friendships.new(addressee: other)
    if friendship.save
      redirect_back_or(other, success: "友達申請を送りました。")
    else
      redirect_back_or(other, danger: friendship.errors.full_messages.first || "申請できませんでした。")
    end
  end

  # 承認（届いた申請だけ）
  def update
    friendship = current_user.received_friendships.pending.find(params[:id])
    friendship.accepted!
    redirect_back_or(friendship.requester, success: "#{friendship.requester.display_name}さんと友達になりました。")
  end

  # 申請の取り消し・断る・友達をやめる
  def destroy
    friendship = Friendship.involving(current_user).find(params[:id])
    other = friendship.other_user(current_user)
    message =
      if friendship.accepted? then "友達を解除しました。"
      elsif friendship.requester_id == current_user.id then "申請を取り消しました。"
      else "申請を断りました。"
      end
    friendship.destroy!
    redirect_back_or(other, notice: message)
  end

  private

  def redirect_back_or(user, flash_hash)
    redirect_back fallback_location: user_path(user), status: :see_other, **flash_hash
  end
end
