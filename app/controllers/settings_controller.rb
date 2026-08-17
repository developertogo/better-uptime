# frozen_string_literal: true

class SettingsController < ApplicationController
  before_action :set_current_context

  def account
    # GET /settings/account
  end

  def update_account
    # PATCH /settings/account
    if @current_user.update(account_params)
      redirect_to settings_account_path, notice: "Account settings updated successfully."
    else
      render :account, status: :unprocessable_entity
    end
  end

  def security
    # GET /settings/security
    @totp_provisioning_uri = @current_user.totp_provisioning_uri if @current_user.totp_enabled?
  end

  def update_security
    # PATCH /settings/security
    if params[:totp_enabled] == "1" || params[:totp_enabled] == true
      @current_user.enable_totp!
    elsif params[:totp_enabled] == "0" || params[:totp_enabled] == false
      @current_user.disable_totp!
    end

    if params[:password].present?
      if @current_user.update(password: params[:password], password_confirmation: params[:password_confirmation])
        redirect_to settings_security_path, notice: "Security credentials updated successfully."
      else
        render :security, status: :unprocessable_entity
      end
    else
      redirect_to settings_security_path, notice: "Security credentials updated successfully."
    end
  end

  def look_and_feel
    # GET /settings/look-n-feel
    @setting = @current_team.organization_setting || @current_team.build_organization_setting
  end

  def update_look_and_feel
    # PATCH /settings/look-n-feel
    @setting = @current_team.organization_setting || @current_team.build_organization_setting
    @setting.update(look_and_feel_params)
    redirect_to settings_look_and_feel_path, notice: "Look & Feel updated successfully."
  end

  def alerts
    # GET /settings/alerts
    @setting = @current_team.organization_setting || @current_team.build_organization_setting
  end

  def update_alerts
    # PATCH /settings/alerts
    @setting = @current_team.organization_setting || @current_team.build_organization_setting
    @setting.update(alerts_params)
    redirect_to settings_alerts_path, notice: "Alert preferences updated successfully."
  end

  def organization
    # GET /settings/organization
    @setting = @current_team.organization_setting || @current_team.build_organization_setting
  end

  def update_organization
    # PATCH /settings/organization
    @setting = @current_team.organization_setting || @current_team.build_organization_setting
    if @setting.update(organization_params)
      redirect_to settings_organization_path, notice: "Organization settings updated successfully."
    else
      render :organization, status: :unprocessable_entity
    end
  end

  def teams
    # GET /settings/teams
    @memberships = @current_team.team_memberships.includes(:user)
    @all_teams = Team.all
  end

  def usage
    # GET /settings/usage
    @monitors_count = UptimeMonitor.count
    @incidents_count = Incident.count
    @status_pages_count = StatusPage.count
    @on_call_count = OnCallSchedule.count
  end

  def billing
    # GET /settings/billing
    @subscription = @current_team.billing_subscription || @current_team.build_billing_subscription
  end

  def single_sign_on
    # GET /settings/sso
    @sso = @current_team.sso_configuration || @current_team.build_sso_configuration
  end

  def update_sso
    # PATCH /settings/sso
    @sso = @current_team.sso_configuration || @current_team.build_sso_configuration
    if @sso.update(sso_params)
      redirect_to settings_sso_path, notice: "Single Sign-On configuration updated successfully."
    else
      render :single_sign_on, status: :unprocessable_entity
    end
  end

  def api_tokens
    # GET /settings/api-tokens
    @api_keys = @current_team.api_keys.order(created_at: :desc)
  end

  def create_api_token
    # POST /settings/api-tokens
    begin
      key, raw_token = ApiKey.generate_for(@current_team, name: params[:name].presence || "Default API Token")
      flash[:new_raw_token] = raw_token
      redirect_to settings_api_tokens_path, notice: "API Token created successfully."
    rescue ActiveRecord::RecordInvalid => e
      flash[:alert] = e.record.errors.full_messages.to_sentence
      redirect_to settings_api_tokens_path
    end
  end

  def destroy_api_token
    # DELETE /settings/api-tokens/:id
    key = @current_team.api_keys.find(params[:id])
    key.soft_delete!
    redirect_to settings_api_tokens_path, notice: "API Token revoked."
  end

  def invite_team_member
    # POST /settings/teams/invite
    user = User.find_or_initialize_by(email: params[:email])
    if user.new_record?
      user.team = @current_team
      user.password = "TmpPass!#{SecureRandom.hex(8)}9"
      user.password_confirmation = user.password
      user.first_name = params[:first_name].presence || "Invited"
      user.last_name = params[:last_name].presence || "User"
      user.role = params[:role].presence || "member"
      user.save!
    end
    @current_team.team_memberships.find_or_create_by!(user: user) do |m|
      m.role = params[:role].presence || "member"
    end
    redirect_to settings_teams_path, notice: "Member invited to team successfully."
  end

  def destroy_team_member
    # DELETE /settings/teams/:id
    membership = @current_team.team_memberships.find(params[:id])
    membership.soft_delete!
    redirect_to settings_teams_path, notice: "Team member removed."
  end

  def update_plan
    # POST /settings/billing/plan
    sub = @current_team.billing_subscription || @current_team.build_billing_subscription
    new_plan = params[:plan_name].presence || "Enterprise"
    sub.update!(
      plan_name: new_plan,
      monitors_limit: (new_plan == "Enterprise" ? 500 : 50),
      status_pages_limit: (new_plan == "Enterprise" ? 50 : 10),
      heartbeats_limit: (new_plan == "Enterprise" ? 500 : 50)
    )
    redirect_to settings_billing_path, notice: "Subscription updated to #{new_plan} plan successfully."
  end

  private

  def set_current_context
    @current_team = Team.first || Team.create!(name: "Production Team", slug: "production")
    @current_user = @current_team.users.first || @current_team.users.create!(
      email: "admin@betteruptime.com",
      password: "Password123!",
      password_confirmation: "Password123!",
      first_name: "Admin",
      last_name: "User",
      role: "owner"
    )
    # Ensure association records exist
    @current_team.organization_setting ||= @current_team.create_organization_setting!(company_name: "BetterUptime Inc.")
    @current_team.billing_subscription ||= @current_team.create_billing_subscription!(plan_name: "Pro")
    @current_team.sso_configuration ||= @current_team.create_sso_configuration!(provider: "saml")
    if @current_team.team_memberships.where(user_id: @current_user.id).empty?
      @current_team.team_memberships.create!(user: @current_user, role: "owner")
    end
  end

  def account_params
    params.require(:user).permit(:first_name, :last_name, :time_zone, :phone_number)
  end

  def security_params
    params.permit(:password, :password_confirmation, :totp_enabled)
  end

  def look_and_feel_params
    params.require(:organization_setting).permit(:primary_color, :dark_mode_default)
  end

  def alerts_params
    params.require(:organization_setting).permit(:email_alerts_enabled, :sms_alerts_enabled, :phone_alerts_enabled, :slack_alerts_enabled, :slack_webhook_url)
  end

  def organization_params
    params.require(:organization_setting).permit(:company_name, :billing_email, :logo_url)
  end

  def sso_params
    params.require(:sso_configuration).permit(:enabled, :provider, :idp_entity_id, :idp_sso_url, :idp_certificate, :enforce_sso)
  end
end
