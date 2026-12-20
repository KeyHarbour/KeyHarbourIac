class Member::TokenWorkspacesController < ApplicationController
  before_action :set_items, except: [ :create, :show, :destroy]

  def show
    @item = TokenWorkspace.find(params[:id])
    @workspace = @item.workspace
    @environment = @item.environment
    @token = @item.generate_token_for(:statefile)
  end

  def new
    super
    logger.debug @item.to_json
    @item.environment = @environment
  end

  def create
    @item = datum.new(item_params)
    logger.debug @item.to_json
    if @item.save

      session[:display_token] = {
        workspace_id: @item.workspace_id,
        environment_id: @item.environment_id
      }
      respond_to do |format|
        format.turbo_stream do
          redirect_to member_token_workspace_path(@item), status: :see_other, notice: t(".updated")
        end
        format.html { redirect_to member_token_workspace_path(@item), notice: "#{datum_name.capitalize} #{t('globals.created')}." }
      end
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @item = TokenWorkspace.find(params[:id])
    @workspace_id = @item.workspace.id
    @environment_id = @item.environment.id
    super
  end

  private
  def back_path
    member_token_workspaces_path(workspace_id: @workspace_id, environment_id: @environment_id)
  end

  def datum_name
    t('.token')
  end

  def datum
    return TokenWorkspace if action_name == 'create'

    @workspace.token_workspaces
  end

  def set_item; end

  def set_items
    @workspace = Workspace.find(params[:workspace_id])
    @environment = Environment.find(params[:environment_id])
  end

  def item_params
    unless params[:token_workspace].present?
      return {}
    end
    params.expect(token_workspace: [
      :environment_id,
      :scopable_id,
      :scopable_type,
      :name,
      :expiration
    ])
  end
end
