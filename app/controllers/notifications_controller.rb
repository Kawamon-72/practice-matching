class NotificationsController < ApplicationController
  def index
    @notifications = Notification.for_user(current_user)
                                 .includes({ visitor: :profile }, { practice_match: [:team, { user: :profile }] }, :diary, :team, :team_event, :team_announcement)
                                 .order(created_at: :desc).limit(100).to_a
    # 表示したあとで既読にする（未読の印は今回だけ出る）
    Notification.unread_for(current_user).update_all(checked: true)
    # まだ返事をしていない友達申請（承認・断るボタンを出す）
    @pending_requests = current_user.incoming_friend_requests.index_by(&:requester_id)
    # まだ返事をしていないチームの招待
    @team_invites = current_user.team_memberships.invited.index_by(&:team_id)
  end
end
