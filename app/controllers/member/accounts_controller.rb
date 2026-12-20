class Member::AccountsController < Member::MemberController
  layout "account"

  def new
    if Current.account
      redirect_to member_root_path
    else
      @item = Current.account ? Current.account : Current.user.build_account
    end
  end

  def create
    @item = datum.new(item_params)
    @item.billing_contact = Current.user.email_address
    if @item.save
      if User.all.count == 1
        Current.user.global_role == :admin
        Current.user.save
      end
      UserRegistration.new(Current.user, @item)
      redirect_to (session[:redirect_to] || member_root_path), notice: "#{datum_name.capitalize} #{t('globals.created')}."
    else
      logger.debug @item.errors.to_yaml
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @item = Current.account
  end

  def show
    redirect_to edit_member_account_path(Current.account)
  end

  def datum
    Account
  end

  def datum_name
    t('activerecord.models.account')
  end

  def back_path
    return member_account_path(@item) if @item && !@item.new_record? && action_name.to_sym != :index
    member_accounts_path
  end

  private
  def set_breadcrumbs
    @breadcrumbs ||= []
  end

  def set_items
  end

  def item_params
    params.expect(account: [ :name, :country_code, :province_code, :first_name, :last_name ])
  end
end
