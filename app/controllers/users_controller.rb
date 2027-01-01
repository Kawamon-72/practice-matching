class UsersController < ApplicationController
  skip_before_action :require_login, only: %i[new create]

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    if @user.save
      auto_login(@user)
      redirect_to root_path, notice: "登録しました。"
    else
      render :new, status: :unprocessable_entity
    end
  end

  # ユーザーのページ（プロフィール＋見られる日記・リポスト）
  def show
    @user = User.includes(profile: %i[sports_tags genre_generation_tags]).find(params[:id])
    return redirect_to(profile_path) if @user == current_user

    @friendship = current_user.friendship_with(@user)
    # チームのメンバー一覧などから来たときは、チームに戻るボタンを出す
    @from_team = Team.find_by(id: params[:team_id]) if params[:team_id].present?
    @from_team = nil unless @from_team&.member?(current_user)
    @hidden = @user.locked? && !current_user.friend_with?(@user)
    @page = @hidden ? DiaryFeed::Page.new([], nil) : DiaryFeed.new(current_user, cursor: params[:cursor]).of(@user)
    render partial: "diaries/feed_frame", locals: { page: @page } if turbo_frame_request?
  end

  # 友達検索：キーワードがなければおすすめを出す
  def search
    @q = params[:q].to_s.strip
    if @q.present?
      @users = User.joins(:profile).where.not(id: current_user.id)
                   .where("profiles.name ILIKE ?", "%#{User.sanitize_sql_like(@q)}%")
                   .includes(profile: %i[sports_tags genre_generation_tags]).limit(30)
    else
      @recommendations = FriendRecommender.new(current_user).call
    end
    @requests = current_user.incoming_friend_requests.includes(requester: :profile)
  end

  private

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation)
  end
end
