# マイページの「ToDo」「目標」欄に渡すデータ（画面表示と、追加後の書き換えの両方で使う）
module MypageHelper
  GOAL_BLOCKS = {
    "monthly" => { title: "1ヶ月の目標", placeholder: "例：練習日記を20日書く" },
    "big" => { title: "目標", placeholder: "例：夏の大会でレギュラーになる" },
    "skill" => { title: "できるようになりたいこと", placeholder: "例：逆シングルで確実に捕る" }
  }.freeze

  def todo_block_locals(date)
    { todos: current_user.workout_todos.where(due_on: date).order(:done, :created_at).to_a, date: date }
  end

  def goal_block_locals(kind)
    month = Date.current.beginning_of_month
    goals = current_user.goals.where(kind: kind).order(:achieved, :created_at)
    past = nil
    if kind == "monthly"
      past = goals.where(target_month: ...month).reorder(target_month: :desc, created_at: :asc).to_a
      goals = goals.where(target_month: month)
    end
    GOAL_BLOCKS.fetch(kind).merge(kind: kind, goals: goals.to_a, target_month: month, past: past)
  end
end
