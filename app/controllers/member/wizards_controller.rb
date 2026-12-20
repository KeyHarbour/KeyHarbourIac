class Member::WizardsController < ApplicationController
  def organization
    @item = Organization.new
  end

  def save_organization
    @item = Current.account.organizations.new(org_params)
    if @item.valid?
      session[:wizard_data] ||= {}
      session[:wizard_data]["organization"] = org_params.to_h
      redirect_to project_member_wizard_path
    else
      render :organization, status: :unprocessable_entity
    end
  end

  def project
    @organization = Current.account.organizations.new(session[:wizard_data]["organization"] )
    @item = @organization.projects.new
  end

  def save_project
    @organization = Current.account.organizations.new(session[:wizard_data]["organization"] )
    @item = @organization.projects.new(prj_params)
    if @item.valid?
      session[:wizard_data] ||= {}
      session[:wizard_data]["project"] = prj_params.to_h
      redirect_to workspace_member_wizard_path
    else
      render :project, status: :unprocessable_entity
    end
  end

  def workspace
    @organization = Current.account.organizations.new(session[:wizard_data]["organization"] )
    @project = @organization.projects.new(session[:wizard_data]["project"])
    @item = @project.workspaces.new
  end

  def save_workspace
    @organization = Current.account.organizations.new(session[:wizard_data]["organization"] )
    @project = @organization.projects.new(session[:wizard_data]["project"])
    @item = @project.workspaces.new(wks_params)
    if @item.valid?
      @organization.save
      @project.save
      @item.save
      redirect_to member_state_stores_path(workspace_id: @item.id)
    else
      render :project, status: :unprocessable_entity
    end
  end

  private

  def org_params
    unless params[:organization].present?
      return {}
    end
    params.expect(organization: [
      :name,
      :description,
      environments_attributes: [ [ :id, :name, :_destroy ] ],
      environment_names: [] ])
  end

  def prj_params
    unless params[:project].present?
      return {}
    end
    params.expect(project: [
      :name,
      :description
    ])
  end

  def wks_params
    unless params[:workspace].present?
      return {}
    end
    params.expect(workspace: [
      :name,
      :description
    ])
  end
end
