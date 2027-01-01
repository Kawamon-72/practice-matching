class TeamAnnouncementsController < ApplicationController
  include TeamScoped
  before_action :set_team
  before_action :require_member!
  before_action :require_staff!, except: %i[index]

  def index
    @new_ids = @team.announcements.where(created_at: @membership.announcements_seen_at..).where.not(user_id: current_user.id).pluck(:id)
    @membership.update_column(:announcements_seen_at, Time.current)
    @announcements = @team.announcements.includes(:team_event, user: :profile).order(created_at: :desc)
  end

  def new
    @announcement = @team.announcements.new
  end

  def create
    @announcement = @team.announcements.new(announcement_params.merge(user: current_user))
    if @announcement.save
      @team.notify_members!(action: "team_announcement", from: current_user, team_announcement: @announcement)
      redirect_to team_announcements_path(@team), success: "お知らせを投稿しました。メンバーに通知しました。"
    else
      flash.now[:danger] = "お知らせを投稿できませんでした。"
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @team.announcements.find(params[:id]).destroy!
    redirect_to team_announcements_path(@team), notice: "お知らせを削除しました。", status: :see_other
  end

  private

  def announcement_params
    params.require(:team_announcement).permit(:title, :body)
  end
end
