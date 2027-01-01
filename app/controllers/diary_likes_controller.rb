class DiaryLikesController < ApplicationController
  include DiaryReactable

  def create
    current_user.diary_likes.find_or_create_by!(diary: @diary)
    back
  end

  def destroy
    current_user.diary_likes.where(diary: @diary).destroy_all
    back
  end
end
