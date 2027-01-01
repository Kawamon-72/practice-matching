class CreateDiaries < ActiveRecord::Migration[8.0]
  def change
    create_table :diaries do |t|
      t.references :user, null: false, foreign_key: true
      t.date :practiced_on, null: false
      t.integer :kind, null: false, default: 0
      t.text :content, null: false
      t.text :reflection
      t.text :next_action
      t.boolean :is_public, null: false, default: false

      t.timestamps
    end
    add_index :diaries, [:is_public, :practiced_on]
  end
end
