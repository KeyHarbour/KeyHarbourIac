class Member::WorkspacesController < Member::MemberController
  def search
    @item = datum.new(item_params)
  end

  def index
    @item = Workspace.build(item_params)
    @query = @item.name || '*'
    filters = []
    filters << "project_id = #{@item.project_id}" if @item.project_id.present?
    filters << "status = #{@item.status}" if @item.status.present?

    search_options = {}
    search_options[:filter] = filters.join(' AND ') if filters.any?

    @pagy, @items = pagy(datum.search(@query, search_options), limit: 10)
  end

  private

  def set_item
    return unless respond_to?(:datum, true)

    @item = datum.find_by(uuid: params.expect(:id))
  end

  def datum
    Workspace
  end

  def back_path
    member_workspaces_path
  end

  def datum_name
    I18n.t('.workspaces')
  end

  def item_params
    unless params[:workspace].present?
      return {}
    end
    params.expect(workspace: [
      :name,
      :description,
      :project_id
    ])
  end
end
