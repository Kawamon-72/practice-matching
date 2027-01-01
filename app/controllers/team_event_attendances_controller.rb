class TeamEventAttendancesController < ApplicationController
  include TeamScoped
  before_action :set_team
  before_action :require_member!

  # 自分の出欠を登録・変更する
  def update
    event = @team.events.find(params[:event_id])
    attendance = event.attendances.find_or_initialize_by(user: current_user)
    attendance.assign_attributes(params.require(:team_event_attendance).permit(:status, :comment))
    if attendance.save
      redirect_to team_event_path(@team, event), success: "出欠を「#{attendance.status_label}」で登録しました。", status: :see_other
    else
      redirect_to team_event_path(@team, event), danger: attendance.errors.full_messages.first, status: :see_other
    end
  end
end
