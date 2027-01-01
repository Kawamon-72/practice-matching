# 練習試合への応募（個人として、またはチームの管理者・監督としてチームで応募）
class LikesController < ApplicationController
  def create
    @practice_match = PracticeMatch.find(params[:practice_match_id])
    back = practice_match_path(@practice_match)

    team = params[:team_id].present? ? current_user.staff_teams.find_by(id: params[:team_id]) : nil
    return redirect_to(back, alert: "そのチームでは応募できません（管理者・監督だけが応募できます）。") if params[:team_id].present? && team.nil?

    if @practice_match.user_id == current_user.id || @practice_match.team&.member?(current_user)
      return redirect_to(back, alert: "自分（自分のチーム）の募集には応募できません。")
    end

    applied = team ? @practice_match.user_practice_matches.exists?(team_id: team.id) : @practice_match.user_practice_matches.exists?(user: current_user, team_id: nil)
    return redirect_to(back, alert: "すでにマッチングしています。") if applied

    @matching = @practice_match.user_practice_matches.build(user: current_user, team: team)

    if @matching.save
      Notification.create(
        visitor_id: current_user.id,
        visited_id: @practice_match.user.id,
        practice_match_id: @practice_match.id,
        action: 'match',
        checked: false
      )
      add_game_to_team_calendars(team)
      redirect_to notifications_path, notice: "マッチング成立！#{'チームの予定に試合を追加しました。' if team || @practice_match.team}"
    else
      redirect_to back, alert: "マッチングに失敗しました。"
    end
  end

  private

  # チームどうし（どちらか一方でも）の試合なら、チームの予定に入れてメンバーに知らせる
  def add_game_to_team_calendars(applicant_team)
    match = @practice_match
    return if match.schedule.blank?

    [[match.team, applicant_team&.name || current_user.display_name],
     [applicant_team, match.host_name]].each do |team, opponent|
      next unless team

      event = team.events.create(kind: :game, title: "練習試合 vs #{opponent}", starts_on: match.schedule,
                                 place: match.place, practice_match: match, user: current_user,
                                 note: "練習試合のマッチングで自動で追加された予定です。")
      team.announce_new_event!(event, by: current_user) if event.persisted?
    end
  end
end
