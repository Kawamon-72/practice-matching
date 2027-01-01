class TeamEventReviewsController < ApplicationController
  include TeamScoped
  before_action :set_team
  before_action :require_member!
  before_action :set_event

  # 振り返りはメンバー・監督の誰でも書き込める
  def create
    review = @event.reviews.new(content: params.dig(:team_event_review, :content), user: current_user)
    if review.save
      redirect_to team_event_path(@team, @event, anchor: "reviews"), success: "振り返りを書き込みました。", status: :see_other
    else
      redirect_to team_event_path(@team, @event, anchor: "reviews"), danger: "振り返りを入力してください。", status: :see_other
    end
  end

  # 消せるのは書いた本人と管理者
  def destroy
    review = @event.reviews.find(params[:id])
    if review.user_id == current_user.id || @team.admin?(current_user)
      review.destroy!
      redirect_to team_event_path(@team, @event, anchor: "reviews"), notice: "振り返りを削除しました。", status: :see_other
    else
      redirect_to team_event_path(@team, @event), alert: "この振り返りは削除できません。", status: :see_other
    end
  end

  private

  def set_event
    @event = @team.events.find(params[:event_id])
  end
end
