class Member::StateStoresController < Member::MemberController
  def index
    @item = datum.build(item_params)
    if params[:workspace_id]
      workspace = Workspace.find(params[:workspace_id])
      @item.workspace_id = workspace.id
      @item.project_id = workspace.project.id
      @item.organization_id = workspace.project.organization.id
    end
    load_projects
    @query = '*'
    filters = []
    env_names = Array(@item.environment&.name).reject(&:blank?)
    filters << "organization_id = #{@item.organization_id}" if @item.organization_id.present?
    filters << "project_id = #{@item.project_id}" if @item.project_id.present?
    filters << "workspace_id = #{@item.workspace_id}" if @item.workspace_id.present?
    filters << "environment_id IN [#{@item.environment_ids.compact_blank.join(', ')}]" if @item.environment_ids.present?
    # filters << "status = #{@item.status}" if @item.status.present?

    search_options = {
      hitsPerPage: 20,
      attributesToHighlight: [ 'name' ],
      sort: [ 'published_at:desc' ]
    }

    search_options[:filter] = filters.join(' AND ') if filters.any?

    @pagy, @items = pagy(datum.search(@query, search_options), limit: 10)
  end

  private

  def datum
    latest_ids = StateStore
      .select("DISTINCT ON (workspace_id, environment_id) id")
      .reorder(:workspace_id, :environment_id, published_at: :desc)

    StateStore.where(id: latest_ids).includes(:environment, workspace: { project: :organization })
  end

  def item_params
    unless params[:state_store].present?
      return {}
    end
    params.expect(state_store: [
      :environment_id,
      :workspace_id,
      :project_id,
      :organization_id,
      :published_at,
      environment_ids: []
    ])
  end

  def load_projects
    org = Current.organizations.find_by(id: @item.organization_id)
    @available_projects = org ? org.projects.order(:name) : Project.none
    @item.project_id = nil unless @available_projects.exists?(id: @item.project_id)
    return unless @item.project_id

    prj = org.projects.find_by(id: @item.project_id)

    @available_workspaces = prj ? prj.workspaces.order(:name) : Workspace.none
    @available_environments = prj ? prj.environments.order(:name) : Environment.none
    @item.workspace_id = nil unless @available_workspaces.exists?(id: @item.workspace_id)
    @item.environment_id = nil unless @available_environments.exists?(id: @item.environment_id)
  end
end
