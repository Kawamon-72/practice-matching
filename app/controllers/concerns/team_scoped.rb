# チーム配下の画面で共通：チームの読み込みと権限チェック
module TeamScoped
  extend ActiveSupport::Concern

  private

  def set_team
    @team = Team.find(params[:team_id] || params[:id])
    @membership = @team.membership_for(current_user)
  end

  def require_member!
    return if @membership&.active?

    redirect_to team_path(@team), alert: "チームのメンバーだけが見られます。"
  end

  def require_staff!
    return if @team.staff?(current_user)

    redirect_to team_path(@team), alert: "管理者か監督・コーチだけができる操作です。"
  end

  def require_admin!
    return if @team.admin?(current_user)

    redirect_to team_path(@team), alert: "管理者だけができる操作です。"
  end
end
