class CreateSettingsModels < ActiveRecord::Migration[8.0]
  def change
    # Organizations / Account customization settings
    create_table :organization_settings do |t|
      t.references :team, null: false, foreign_key: true
      t.string :company_name, default: "BetterUptime Inc."
      t.string :billing_email, default: "billing@betteruptime.com"
      t.string :primary_color, default: "#2563EB"
      t.string :logo_url
      t.boolean :dark_mode_default, default: true
      t.boolean :email_alerts_enabled, default: true
      t.boolean :sms_alerts_enabled, default: true
      t.boolean :phone_alerts_enabled, default: false
      t.boolean :slack_alerts_enabled, default: false
      t.string :slack_webhook_url
      t.timestamps
    end

    # Single Sign-On (SAML / OIDC config)
    create_table :sso_configurations do |t|
      t.references :team, null: false, foreign_key: true
      t.boolean :enabled, default: false
      t.string :provider, default: "saml" # saml, oidc, google, okta
      t.string :idp_entity_id
      t.string :idp_sso_url
      t.text :idp_certificate
      t.boolean :enforce_sso, default: false
      t.timestamps
    end

    # Billing & Subscription
    create_table :billing_subscriptions do |t|
      t.references :team, null: false, foreign_key: true
      t.string :stripe_customer_id
      t.string :stripe_subscription_id
      t.string :plan_name, default: "Pro" # free, pro, enterprise
      t.string :status, default: "active" # active, trialing, past_due, canceled
      t.integer :monitors_limit, default: 50
      t.integer :heartbeats_limit, default: 50
      t.integer :status_pages_limit, default: 10
      t.datetime :current_period_end, default: -> { "DATETIME('now', '+30 days')" }
      t.timestamps
    end

    # Team Members / Invites
    create_table :team_memberships do |t|
      t.references :team, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :role, default: "member" # owner, admin, member, viewer
      t.timestamps
    end
  end
end
