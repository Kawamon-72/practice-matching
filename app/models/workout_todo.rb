class WorkoutTodo < ApplicationRecord
  belongs_to :user

  validates :title, presence: true, length: { maximum: 100 }
  validates :due_on, presence: true
end
