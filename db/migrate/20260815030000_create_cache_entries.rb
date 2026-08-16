# frozen_string_literal: true

class CreateCacheEntries < ActiveRecord::Migration[8.0]
  def change
    create_table :cache_entries, id: false do |t|
      t.string :key, null: false, primary_key: true
      t.binary :value, null: false
      t.datetime :expires_at
      t.datetime :created_at, null: false
    end

    add_index :cache_entries, :expires_at
  end
end
