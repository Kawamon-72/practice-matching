# チームの活動の投稿（公開ならだれでも、非公開ならメンバーだけが見られる）
class TeamPostsController < ApplicationController
  include TeamScoped
  before_action :set_team
  before_action :require_staff!, only: %i[new create]

  def index
    @page = DiaryFeed.new(current_user, cursor: params[:cursor]).team_posts(@team)
    render partial: "diaries/feed_frame", locals: { page: @page } if turbo_frame_request?
  end

  def new
    @diary = @team.posts.new(practiced_on: Date.current, is_public: true, kind: :team_practice)
  end

  def create
    @diary = @team.posts.new(post_params.merge(user: current_user, kind: :team_practice))
    media = Array(params.dig(:diary, :media)).reject(&:blank?)
    @diary.media.attach(media) if media.any?
    if @diary.save
      redirect_to team_posts_path(@team), success: "活動を投稿しました。"
    else
      flash.now[:danger] = "投稿できませんでした。"
      render :new, status: :unprocessable_entity
    end
  end

  private

  def post_params
    params.require(:diary).permit(:practiced_on, :content, :is_public)
  end
end
