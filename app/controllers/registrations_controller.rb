class RegistrationsController < AuthController
  allow_unauthenticated_access
  layout "public"
  before_action :identify_token

  def new
    session[:redirect_to] = params[:redirect_url] if params[:redirect_url]
    @user = User.new(user_params)
  end

  def create
    @user = User.new(user_params)
    @user.prefered_language = I18n.locale
    if @user.save
      start_new_session_for @user
      redirect_to root_path, notice: t('controllers.registrations.signed_up')
    else
      flash.now[:alert] = t('controllers.registrations.sign_up_failed')
      render :new, status: :unprocessable_entity
    end
  end

  private

  def identify_token
    logger.debug "Validate if registration is public".green
    return true

    logger.debug "Registration is invite only, do we have a valid invite token?".green
    redirect_to errors_e403_invite_path and return unless params[:invite_token]

    @invite = Invite.find_by_token_for(:invite, params[:invite_token])
    redirect_to errors_e403_invite_path and return unless @invite
  end

  def user_params
    unless params[:user].present?
      return {}
    end
    params.require(:user).permit(:email_address, :password, :password_confirmation, :invitation_token, :prefered_language)
  end
end
