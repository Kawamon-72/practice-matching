class TeamMembershipsController < ApplicationController
  include TeamScoped
  before_action :set_team
  before_action :set_target, only: %i[update destroy]

  # user_id あり：管理者が友達を招待 ／ なし：自分から参加申請
  def create
    if params[:user_id].present?
      return require_admin! unless @team.admin?(current_user)

      user = User.find(params[:user_id])
      membership = @team.memberships.new(user: user, status: :invited)
      saved = TeamMembership.transaction do
        membership.save && Notification.notify!(action: "team_invite", from: current_user, to: user, team: @team)
      end
      if saved
        back success: "#{user.display_name}さんを招待しました。"
      else
        back danger: "招待できませんでした（すでに招待・参加済みです）。"
      end
    else
      membership = @team.memberships.new(user: current_user, status: :requested)
      saved = TeamMembership.transaction do
        next false unless membership.save

        User.where(id: @team.memberships.active.admin.select(:user_id)).find_each do |admin|
          Notification.notify!(action: "team_request", from: current_user, to: admin, team: @team)
        end
        true
      end
      if saved
        back success: "参加申請を送りました。管理者の承認をお待ちください。"
      else
        back danger: "参加申請できませんでした。"
      end
    end
  end

  # 招待を受ける（本人）／申請を承認する（管理者）／役割を変える（管理者）
  def update
    if @target.invited? && @target.user_id == current_user.id
      @target.active!
      notify_join(@target, from: current_user)
      redirect_to team_path(@team), success: "#{@team.name}に参加しました。"
    elsif @target.requested? && @team.admin?(current_user)
      @target.active!
      Notification.notify!(action: "team_join", from: current_user, to: @target.user, team: @team)
      back success: "#{@target.user.display_name}さんの参加を承認しました。"
    elsif @target.active? && @team.admin?(current_user) && params[:role].in?(TeamMembership.roles.keys)
      return back(danger: "管理者が1人もいなくなるため変更できません。") if last_admin?(@target) && params[:role] != "admin"

      @target.update!(role: params[:role])
      back success: "#{@target.user.display_name}さんを「#{@target.role_label}」にしました。"
    else
      back alert: "この操作はできません。"
    end
  end

  # 招待を断る・申請を取り消す（本人）／申請を断る・招待を取り消す・メンバーを外す（管理者）／チームを抜ける（本人）
  def destroy
    own = @target.user_id == current_user.id
    return back(alert: "この操作はできません。") unless own || @team.admin?(current_user)
    return back(danger: "最後の管理者はチームを抜けられません。ほかの人を管理者にしてください。") if @target.active? && last_admin?(@target)

    message =
      if @target.invited? then own ? "招待を断りました。" : "招待を取り消しました。"
      elsif @target.requested? then own ? "参加申請を取り消しました。" : "参加申請を断りました。"
      else own ? "#{@team.name}を抜けました。" : "#{@target.user.display_name}さんをチームから外しました。"
      end
    @target.destroy!
    return redirect_to(teams_path, notice: message, status: :see_other) if own

    back notice: message
  end

  private

  def set_target
    @target = @team.memberships.find(params[:id])
  end

  def last_admin?(membership)
    membership.admin? && @team.memberships.active.admin.count <= 1
  end

  def notify_join(membership, from:)
    User.where(id: @team.memberships.active.admin.select(:user_id)).where.not(id: from.id).find_each do |admin|
      Notification.notify!(action: "team_joined", from: from, to: admin, team: @team)
    end
  end

  # 管理者の操作はメンバー画面へ、それ以外はチームのページ（または元の画面）へ戻す
  def back(**flash_hash)
    if @team.admin?(current_user)
      redirect_to members_team_path(@team), status: :see_other, **flash_hash
    else
      redirect_back_to team_path(@team), **flash_hash
    end
  end
end
