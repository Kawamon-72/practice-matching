# いいね・リポスト共通：公開日記かつ鍵アカウントでない他人の日記だけ受け付ける
module DiaryReactable
  extend ActiveSupport::Concern

  included do
    before_action :set_reactable_diary
  end

  private

  def set_reactable_diary
    @diary = Diary.find(params[:diary_id])
    # 取り消しは、条件が変わったあとでもできるようにする
    return if action_name == "destroy"
    return if @diary.reactable_by?(current_user)

    redirect_back fallback_location: diaries_path, status: :see_other,
                  alert: "この日記にはいいね・リポストできません。"
  end

  # ボタンの部分だけ差し替える（同じ日記が画面に複数あっても全部更新）
  def back(**flash_hash)
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace_all(".pm-react-d#{@diary.id}",
                                                      partial: "diaries/reactions", locals: { diary: @diary.reload })
      end
      format.html { redirect_back fallback_location: diary_path(@diary), status: :see_other, **flash_hash }
    end
  end
end
