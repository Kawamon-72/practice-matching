class LikesController < ApplicationController
  def create
    @practice_match = PracticeMatch.find(params[:practice_match_id])

    if @practice_match.user_id == current_user.id
      redirect_to practice_match_path(@practice_match), alert: "自分の募集には応募できません。"
      return
    end

    if @practice_match.user_practice_matches.exists?(user: current_user)
      redirect_to practice_match_path(@practice_match), alert: "すでにマッチングしています。"
      return
    end

    @matching = @practice_match.user_practice_matches.build(user: current_user)

    if @matching.save
      Notification.create(
        visitor_id: current_user.id,
        visited_id: @practice_match.user.id,
        practice_match_id: @practice_match.id,
        action: 'match',
        checked: false
      )

      redirect_to notifications_path, notice: "マッチング成立！"
    else
      redirect_to practice_match_path(@practice_match), alert: "マッチングに失敗しました。"
    end
  end
end
