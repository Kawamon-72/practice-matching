class TeamEventsController < ApplicationController
  include TeamScoped
  before_action :set_team
  before_action :require_member!
  before_action :require_staff!, except: %i[show]
  before_action :set_event, only: %i[show edit update destroy]

  # 予定の詳細：出欠と振り返り
  def show
    @attendances = @event.attendances.includes(user: :profile).to_a
    @my_attendance = @attendances.find { |a| a.user_id == current_user.id }
    @members = @team.members.includes(:profile).to_a
    @roles = @team.memberships.active.pluck(:user_id, :role).to_h
    @reviews = @event.reviews.includes(user: :profile).order(:created_at)
    @review = @event.reviews.new
  end

  def new
    @event = @team.events.new(starts_on: params[:on].presence || Date.current, kind: :practice)
  end

  def create
    @event = @team.events.new(event_params.merge(user: current_user))
    if @event.save
      @team.announce_new_event!(@event, by: current_user)
      redirect_to team_event_path(@team, @event), success: "予定を追加しました。お知らせに載せ、メンバーに通知しました。"
    else
      flash.now[:danger] = "予定を追加できませんでした。"
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @event.update(event_params)
      lines = @event.change_lines
      if lines.any?
        announce!("【予定変更】#{@event.when_label} #{@event.title}", lines.join("\n"), event: @event)
        redirect_to team_event_path(@team, @event), success: "予定を更新しました。変更内容をお知らせに載せ、メンバーに通知しました。"
      else
        redirect_to team_event_path(@team, @event), notice: "変更はありませんでした。"
      end
    else
      flash.now[:danger] = "予定を更新できませんでした。"
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    label = "#{@event.when_label} #{@event.title}"
    @event.destroy!
    announce!("【予定中止】#{label}", "この予定は取りやめになりました。")
    redirect_to team_path(@team), notice: "予定を削除しました。中止をお知らせに載せ、メンバーに通知しました。", status: :see_other
  end

  private

  # 予定の変更・中止をお知らせに載せ、メンバーに通知する
  def announce!(title, body, event: nil)
    announcement = @team.announcements.create!(title: title.truncate(50), body: body, user: current_user, team_event: event)
    @team.notify_members!(action: "team_announcement", from: current_user, team_announcement: announcement)
  end

  def set_event
    @event = @team.events.find(params[:id])
  end

  def event_params
    params.require(:team_event).permit(:kind, :title, :starts_on, :start_time, :place, :note)
  end
end
