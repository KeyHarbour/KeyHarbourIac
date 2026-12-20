class ApplicationController < ActionController::Base
  include Authentication
  include Pagy::Method
  before_action :check_password_change
  before_action :set_locale
  before_action { Pagy::I18n.locale = I18n.locale }
  before_action :registration_step_2!
  before_action :set_items
  before_action :set_item, only: %i[ edit update destroy show]
  allow_browser versions: :modern
  layout "application"

  helper_method :back_path
  helper_method :datum_name
  helper_method :current_user

  def except_organization_controller?
    self.class.in?(%w[OrganizationsController])
  end

  def registration_step_2!
    return if Current.account
    logger.debug "Pas de account !!!".red
  end

  def current_user
    @current_user ||= User.find(session[:user_id]) if session[:user_id]
  end

  def validate_organization
    # logger.debug Current.user.email_address
    # if Current.account.organization.nil?
    #   redirect_to new_organization_path
    # end
  end

  def index
    @pagy, @items = pagy(datum.all)
  end

  def show
    # @item = datum.find(params[:id])
  end

  def edit
  end

  def new
    @item = datum.new
    logger.debug @item.to_json
  end

  def create
    @item = datum.new(item_params)
    logger.debug @item.to_json
    if @item.save
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.action(:refresh, "")
        end
        format.html { redirect_to back_path, notice: "#{datum_name.capitalize} #{t('globals.created')}." }
      end
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    logger.debug "Update".green
    if @item.update(item_params)
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.action(:refresh, "")
        end
        format.html { redirect_to back_path, notice: "#{datum_name.capitalize} #{t('globals.updated')}." }
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @item.respond_to?(:status)
      @item.archived!
      @item = nil
    else
      @item.destroy!
    end
    redirect_to back_path, status: :see_other, notice: "#{datum_name.capitalize} #{t('globals.destroyed')}."
  end

  private

  def check_password_change
    # if authenticated? && !Current.user
    #   reset_session # Efface complètement le contenu de la session courante
    #   cookies.clear # Supprime tous les cookies du domaine
    #   render json: { status: "Session et cookies nettoyés avec succès !" }
    # end
    if authenticated? && Current.user && Current.user.password_change_required?
      allowed_pages = (controller_name == "users" && action_name.in?([ "edit", "update" ]))

      is_logout = (controller_name == "sessions" && action_name == "destroy")

      unless allowed_pages || is_logout
        redirect_to edit_user_path(Current.user), alert: t('controllers.application.password_change_required')
      end
    end
  end

  def set_breadcrumb_actions
    # @breadcrumbs << { name: "All" } if action_name.to_sym == :index
    @breadcrumbs << { name: t('globals.new') } if %i[create new].include?(action_name.to_sym)
    @breadcrumbs << { name: t('globals.update') } if %i[edit update].include?(action_name.to_sym)
    # @breadcrumbs << { name: "Details" } if %i[show].include?(action_name.to_sym)
  end

  def set_locale
    I18n.locale = params[:locale] || (Current.user ? Current.user.prefered_language : I18n.default_locale)
    # logger.debug "Locale set to '#{I18n.locale}'".red
  end

  def default_url_options
    { locale: I18n.locale }
  end

  def set_item
    return unless respond_to?(:datum, true)

    @item = datum.find(params.expect(:id))
  end

  def set_parent_item; end

  def set_breadcrumbs; end

  def back_path; end

  def set_parent_obj; end

  def set_items; end

  def set_organization; end

  def log_history
    return unless Current.user.present? && @organization.present?

    ActionLog.create!(
      user_id: Current.user.id,
      organization_id: @organization.id,
      controller: params[:controller],
      action: params[:action],
      action_id: @item&.id,
      method_type: request.method
    )
  end
end
