class WorkoutTodosController < ApplicationController
  include MypageHelper

  def create
    todo = current_user.workout_todos.new(todo_params)
    todo.due_on ||= Date.current
    if todo.save
      respond(todo.due_on, success: "ToDoを追加しました。")
    else
      respond(todo.due_on, danger: todo.errors.full_messages.join("、"))
    end
  end

  def update
    todo = current_user.workout_todos.find(params[:id])
    todo.update(done: params.dig(:workout_todo, :done) == "1")
    respond(todo.due_on)
  end

  def destroy
    todo = current_user.workout_todos.find(params[:id])
    todo.destroy!
    respond(todo.due_on, notice: "ToDoを削除しました。")
  end

  private

  # ToDoの欄だけを書き換える（画面全体は読み込み直さない）
  def respond(date, **flash_hash)
    respond_to do |format|
      format.turbo_stream do
        flash_hash.each { |k, v| flash.now[k] = v }
        render turbo_stream: [
          turbo_stream.replace("todo-block", partial: "profiles/todo_block", locals: todo_block_locals(date)),
          turbo_stream.update("flash", partial: "layouts/flash")
        ]
      end
      format.html do
        path = date == Date.current ? profile_path : profile_path(date: date)
        redirect_to path, status: :see_other, **flash_hash
      end
    end
  end

  def todo_params
    params.require(:workout_todo).permit(:title, :due_on)
  end
end
