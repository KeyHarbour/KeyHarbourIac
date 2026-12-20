class Member::ProjectsController < Member::MemberController
  def search
    @item = datum.new(item_params)
  end

  def index
    @item = datum.build(item_params)
    @query = @item.name || '*'
    filters = []
    env_names = Array(@item.environment_names).reject(&:blank?)
    filters << "organization_id = #{@item.organization_id}" if @item.organization_id.present?
    filters << "status = #{@item.status}" if @item.status.present?

    search_options = {
      hitsPerPage: 20,
      attributesToHighlight: [ 'name' ]
    }

    search_options[:filter] = filters.join(' AND ') if filters.any?

    @pagy, @items = pagy(datum.search(@query, search_options), limit: 10)
  end

  private

  def set_item
    return unless respond_to?(:datum, true)

    @item = datum.find_by(uuid: params.expect(:id))
  end

  def datum
    Current.projects
  end

  def back_path
    member_projects_path
  end

  def datum_name
    I18n.t('.projects')
  end

  def item_params
    unless params[:project].present?
      return {}
    end
    params.expect(project: [
      :name,
      :description,
      :organization_id,
    ])
  end
end
