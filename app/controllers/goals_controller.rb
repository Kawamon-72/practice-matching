class GoalsController < ApplicationController
  include MypageHelper

  def create
    goal = current_user.goals.new(goal_params)
    goal.target_month ||= Date.current if goal.monthly?
    if goal.save
      respond(goal.kind, success: "目標を追加しました。")
    else
      respond(goal.kind, danger: goal.errors.full_messages.join("、"))
    end
  end

  def update
    goal = current_user.goals.find(params[:id])
    goal.update(achieved: params.dig(:goal, :achieved) == "1")
    respond(goal.kind)
  end

  def destroy
    goal = current_user.goals.find(params[:id])
    goal.destroy!
    respond(goal.kind, notice: "目標を削除しました。")
  end

  private

  # 追加・チェックした欄だけを書き換える（画面全体は読み込み直さない）
  def respond(kind, **flash_hash)
    kind = Goal.kinds.key?(kind.to_s) ? kind.to_s : "big"
    respond_to do |format|
      format.turbo_stream do
        flash_hash.each { |k, v| flash.now[k] = v }
        render turbo_stream: [
          turbo_stream.replace("goal-block-#{kind}", partial: "profiles/goal_block", locals: goal_block_locals(kind)),
          turbo_stream.update("flash", partial: "layouts/flash")
        ]
      end
      format.html { redirect_to profile_path, status: :see_other, **flash_hash }
    end
  end

  def goal_params
    params.require(:goal).permit(:kind, :title, :target_month)
  end
end
