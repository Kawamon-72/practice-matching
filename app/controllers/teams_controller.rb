class TeamsController < ApplicationController
  include TeamScoped
  before_action :set_team, except: %i[index new create]
  before_action :require_member!, only: %i[members reviews chat]
  before_action :require_admin!, only: %i[edit update destroy]

  # 所属チーム・届いた招待・チームを探す
  def index
    @teams = current_user.teams.includes(:active_memberships).order(:name)
    @my_memberships = current_user.team_memberships.active.index_by(&:team_id)
    @invitations = current_user.team_memberships.invited.includes(:team).order(created_at: :desc)
    @requests = current_user.team_memberships.requested.includes(:team).order(created_at: :desc)
    @q = params[:q].to_s.strip
    if @q.present?
      @found = Team.where("name ILIKE :q OR sport ILIKE :q OR location ILIKE :q", q: "%#{Team.sanitize_sql_like(@q)}%")
                   .where.not(id: current_user.team_memberships.select(:team_id)).includes(:active_memberships).order(:name).limit(30)
    end
  end

  # チームのトップ：これからの予定・お知らせ・終わった予定（メンバー以外はチーム紹介と参加申請だけ）
  def show
    # メンバー以外には、公開している活動の投稿を少しだけ見せる
    @public_posts = @team.posts.published.includes(*DiaryFeed::PRELOAD).order(created_at: :desc).limit(3) unless @membership&.active?
    return unless @membership&.active?

    # 前回見たあとに追加された予定に「NEW」をつけ、見たことにする
    @new_event_ids = @team.events.where(created_at: @membership.events_seen_at..).where.not(user_id: current_user.id).pluck(:id)
    @membership.update_column(:events_seen_at, Time.current)
    @upcoming = @team.events.upcoming.includes(:attendances).limit(10)
    @past = @team.events.past.includes(:reviews).limit(5)
    @announcement = @team.announcements.includes(user: :profile).order(created_at: :desc).first
    # チームとして出している練習試合の募集（これからの分）
    @matches = @team.practice_matches.where(schedule: Date.current..).or(@team.practice_matches.where(schedule: nil))
                    .includes(:user_practice_matches).order(:schedule)
  end

  def new
    @team = Team.new
  end

  def create
    @team = Team.new(team_params)
    if @team.save
      @team.memberships.create!(user: current_user, role: :admin, status: :active)
      redirect_to team_path(@team), success: "チームを作成しました。メンバーを招待しましょう。"
    else
      flash.now[:danger] = "チームを作成できませんでした。"
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @team.update(team_params)
      redirect_back_to team_path(@team), success: (team_params.keys == ["image"] ? "チームの写真を変更しました。" : "チーム情報を更新しました。")
    else
      flash.now[:danger] = "チーム情報を更新できませんでした。"
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @team.destroy!
    redirect_to teams_path, notice: "チームを削除しました。", status: :see_other
  end

  # メンバー一覧（管理者は招待・承認・役割変更もここで）
  def members
    memberships = @team.memberships.includes(user: :profile)
    @active = memberships.select(&:active?).sort_by { |m| [-TeamMembership.roles[m.role], m.user.display_name] }
    @requested = memberships.select(&:requested?)
    @invited = memberships.select(&:invited?)
    return unless @team.admin?(current_user)

    taken = memberships.map(&:user_id)
    @invitable = current_user.friends.where.not(id: taken).includes(:profile).sort_by(&:display_name)
  end

  # 練習・試合の振り返り（今日までの予定ごとに、書き込みをまとめて見る）
  def reviews
    @events = @team.events.where(starts_on: ..Date.current)
                   .includes(reviews: { user: :profile })
                   .order(starts_on: :desc, start_time: :desc).limit(50)
    @roles = @team.memberships.active.pluck(:user_id, :role).to_h
  end

  # グループチャット
  def chat
    redirect_to chat_room_path(@team.chat_room!)
  end

  private

  def team_params
    params.require(:team).permit(:name, :sport, :location, :introduction, :image)
  end
end
