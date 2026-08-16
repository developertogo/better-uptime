# frozen_string_literal: true

class CreateUsersAndTeams < ActiveRecord::Migration[8.0]
  def change
    # 1. Teams / Organizations
    create_table :teams do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.string :plan, default: "pro"
      t.timestamps
    end
    add_index :teams, :slug, unique: true

    # 2. Users (Authentication, TOTP MFA, Roles)
    create_table :users do |t|
      t.references :team, null: false, foreign_key: true
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.string :role, null: false, default: "member" # owner, admin, member, viewer
      t.string :time_zone, default: "UTC"
      t.string :phone_number
      t.string :totp_secret # For TOTP 2FA (rotp)
      t.boolean :totp_enabled, default: false
      t.datetime :last_sign_in_at
      t.timestamps
    end
    add_index :users, :email, unique: true

    # 3. Team API Keys
    create_table :api_keys do |t|
      t.references :team, null: false, foreign_key: true
      t.string :name, null: false
      t.string :token_digest, null: false
      t.string :token_prefix, null: false
      t.datetime :last_used_at
      t.timestamps
    end
    add_index :api_keys, :token_prefix
  end
end
