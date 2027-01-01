class PracticeMatchesController < ApplicationController
  before_action :set_practice_match, only: %i[ show edit update destroy ]
  before_action :require_login, only: [:create, :update, :destroy]
  before_action :ensure_owner, only: %i[ edit update destroy ]
  # 募集の一覧と詳細は、SNSから来た人もログインなしで見られる
  skip_before_action :require_login, only: %i[index show]
  # GET /practice_matches or /practice_matches.json
  def index
    @q = PracticeMatch.ransack(params[:q])
    @practice_matches = @q.result(distinct: true).includes(:team, :prefecture_tags, :city_tags, user: { profile: [:sports_tags, :genre_generation_tags] })
  end

  # GET /practice_matches/mine 自分が募集した一覧
  def mine
    @practice_matches = current_user.own_practice_matches
                                    .includes(:team, :prefecture_tags, :city_tags, :user_practice_matches)
                                    .order(schedule: :asc)
  end

  # GET /practice_matches/1 or /practice_matches/1.json
  def show
    @practice_match = PracticeMatch.find(params[:id])
  end

  # GET /practice_matches/new
  def new
    # チームのページから来たときは、そのチームを選んだ状態にする（管理者・監督のみ）
    team_id = params[:team_id] if params[:team_id].present? && current_user.staff_teams.exists?(id: params[:team_id])
    @practice_match = PracticeMatch.new(team_id: team_id)
  end

  # GET /practice_matches/1/edit
  def edit
    @practice_match = PracticeMatch.find(params[:id])
  end

  # POST /practice_matches or /practice_matches.json
  def create
    Rails.logger.debug "★★ current_user: #{current_user.inspect}"
    @practice_match = current_user.own_practice_matches.new(practice_match_params)
  
    if @practice_match.save
      # prefecture_tag_name, city_tag_name は保存後に個別処理
      if params[:practice_match][:prefecture_tag_name].present?
        prefecture_tag = PrefectureTag.find_or_create_by(name: params[:practice_match][:prefecture_tag_name])
        @practice_match.prefecture_tags << prefecture_tag unless @practice_match.prefecture_tags.include?(prefecture_tag)
      end
  
      if params[:practice_match][:city_tag_name].present?
        city_tag = CityTag.find_or_create_by(name: params[:practice_match][:city_tag_name])
        @practice_match.city_tags << city_tag unless @practice_match.city_tags.include?(city_tag)
      end

      redirect_to root_path, notice: '募集が作成されました。'
    else
      Rails.logger.debug "==== PracticeMatch save errors: #{@practice_match.errors.full_messages} ===="
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /practice_matches/1 or /practice_matches/1.json
  def update
    prefecture_tag_name = params[:practice_match][:prefecture_tag_name]
    city_tag_name = params[:practice_match][:city_tag_name]
    
    if @practice_match.update(practice_match_params.except(:prefecture_tag_name, :city_tag_name))
      if prefecture_tag_name.present?
        tag = PrefectureTag.find_or_create_by(name: prefecture_tag_name)
        @practice_match.prefecture_tags << tag unless @practice_match.prefecture_tags .include?(tag)
      end
  
      if city_tag_name.present?
        tag = CityTag.find_or_create_by(name: city_tag_name)
        @practice_match.city_tags << tag unless @practice_match.city_tags.include?(tag)
      end
      
      redirect_to @practice_match, notice: "練習試合の募集内容を変更しました。" 
    else
      render :edit, status: :unprocessable_entity 
    end
  end

  # DELETE /practice_matches/1 or /practice_matches/1.json
  def destroy
    @practice_match.destroy!
    # 「自分の募集一覧」から削除した場合は一覧に戻る
    back_path = params[:from] == "mine" ? mine_practice_matches_path : root_path
    redirect_to back_path, status: :see_other, notice: "練習試合募集を削除しました。"
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_practice_match
      @practice_match = PracticeMatch.find(params[:id])
    end

    # 募集の作成者以外は編集・更新・削除できないようにする
    def ensure_owner
      return if @practice_match.user_id == current_user&.id

      redirect_to practice_match_path(@practice_match), alert: "他のユーザーの募集は編集・削除できません。"
    end

    # Only allow a list of trusted parameters through.コメント ストパラフォームのやつも作成？
    def practice_match_params
      permitted = params.require(:practice_match).permit(:schedule, :place, :remarks, :prefecture_tag_name, :city_tag_name, :team_id, :latitude, :longitude, :address)
      # チームで募集できるのは、そのチームの管理者・監督だけ
      permitted[:team_id] = nil if permitted[:team_id].present? && !current_user.staff_teams.exists?(id: permitted[:team_id])
      permitted
    end
end
