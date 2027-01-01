class DiariesController < ApplicationController
  # 公開の日記・チームの投稿は、SNSから来た人もログインなしで見られる
  skip_before_action :require_login, only: %i[show]
  before_action :set_diary, only: %i[show edit update destroy visibility]
  before_action :ensure_owner, only: %i[edit update destroy visibility]

  # みんなの日記（公開日記とリポストを新しい順に）
  def index
    @page = DiaryFeed.new(current_user, cursor: params[:cursor]).everyone
    render partial: "diaries/feed_frame", locals: { page: @page } if turbo_frame_request?
  end

  # 自分の日記（公開・非公開すべて）
  def mine
    @page = DiaryFeed.new(current_user, cursor: params[:cursor]).mine
    render partial: "diaries/feed_frame", locals: { page: @page, show_author: true } if turbo_frame_request?
  end

  def show
    return if @diary.viewable_by?(current_user)
    return redirect_to(login_path, alert: "この日記を見るにはログインしてください。") unless logged_in?

    redirect_to diaries_path, alert: @diary.team_post? ? "この投稿はチームのメンバーだけが見られます。" : "この日記は見られません（非公開か、鍵アカウントの日記です）。"
  end

  # 公開・非公開をその場で切り替える
  def visibility
    @diary.update!(is_public: !@diary.is_public?)
    message = @diary.is_public? ? "公開にしました。" : (@diary.team_post? ? "チームのメンバーだけに見える設定にしました。" : "自分だけに見える設定にしました。")
    redirect_back_to diary_path(@diary), success: message
  end

  def new
    @diary = current_user.diaries.new(practiced_on: Date.current)
  end

  def edit; end

  def create
    @diary = current_user.diaries.new(diary_params)
    @diary.media.attach(new_media) if new_media.any?
    if @diary.save
      redirect_to @diary, success: "日記を投稿しました。"
    else
      flash.now[:danger] = "日記を投稿できませんでした。"
      render :new, status: :unprocessable_entity
    end
  end

  def update
    @diary.assign_attributes(diary_params)
    # 選んだ写真・動画だけ外し、新しく選んだものは追加する
    remove_ids = Array(params.dig(:diary, :remove_media_ids)).reject(&:blank?).map(&:to_i)
    removed = @diary.media.select { |m| remove_ids.include?(m.id) }

    if @diary.media.size - removed.size + new_media.size > Diary::MAX_FILES
      @diary.valid?
      @diary.errors.add(:base, "写真・動画は#{Diary::MAX_FILES}件までです")
      flash.now[:danger] = "日記を更新できませんでした。"
      return render :edit, status: :unprocessable_entity
    end

    @diary.media.attach(new_media) if new_media.any?
    if @diary.errors.empty? && @diary.save
      removed.each(&:purge_later)
      redirect_to @diary, success: "日記を更新しました。"
    else
      flash.now[:danger] = "日記を更新できませんでした。"
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    team = @diary.team
    @diary.destroy!
    return redirect_to(team_posts_path(team), success: "投稿を削除しました。", status: :see_other) if team

    redirect_to mine_diaries_path, success: "日記を削除しました。", status: :see_other
  end

  private

  def set_diary
    @diary = Diary.find(params[:id])
  end

  def ensure_owner
    return if @diary.editable_by?(current_user)

    redirect_to diaries_path, alert: "この日記は編集・削除できません。"
  end

  def diary_params
    params.require(:diary).permit(:practiced_on, :kind, :content, :reflection, :next_action, :is_public)
  end

  def new_media
    @new_media ||= Array(params.dig(:diary, :media)).reject(&:blank?)
  end
end
