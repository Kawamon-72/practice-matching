class NotificationsController < ApplicationController
  def index
    @notifications = Notification.for_user(current_user)
                                 .includes({ visitor: :profile }, { practice_match: { user: :profile } }, :diary)
                                 .order(created_at: :desc).limit(100).to_a
    # 表示したあとで既読にする（未読の印は今回だけ出る）
    Notification.unread_for(current_user).update_all(checked: true)
    # まだ返事をしていない友達申請（承認・断るボタンを出す）
    @pending_requests = current_user.incoming_friend_requests.index_by(&:requester_id)
  end
end
