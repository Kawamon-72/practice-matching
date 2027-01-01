class RepostsController < ApplicationController
  include DiaryReactable

  def create
    current_user.reposts.find_or_create_by!(diary: @diary)
    back(notice: "リポストしました。")
  end

  def destroy
    current_user.reposts.where(diary: @diary).destroy_all
    back(notice: "リポストを取り消しました。")
  end
end
