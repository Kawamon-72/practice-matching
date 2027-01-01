class CreateGoals < ActiveRecord::Migration[8.0]
  def change
    create_table :goals do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :kind, null: false, default: 0
      t.string :title, null: false
      t.date :target_month
      t.boolean :achieved, null: false, default: false

      t.timestamps
    end
  end
end
