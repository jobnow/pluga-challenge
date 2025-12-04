# frozen_string_literal: true

class CreateSnippets < ActiveRecord::Migration[8.0]
  def change
    create_table :snippets do |t|
      t.text :text, null: false
      t.text :summary, null: false

      t.timestamps
    end
  end
end

