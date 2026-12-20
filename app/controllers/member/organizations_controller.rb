class Member::OrganizationsController < Member::MemberController
  def search
    @item = datum.new(item_params)
  end

  def index
    @item = datum.build(item_params)
    @query = @item.name || '*'
    filters = []
    env_names = Array(@item.environment_names).reject(&:blank?)
    filters << "environment_names IN [#{env_names.join(', ')}]" if env_names.any?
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
    Current.organizations.not_archived.current_user(Current)
  end

  def back_path
    member_organizations_path
  end

  def datum_name
    I18n.t('.organization')
  end

  def item_params
    unless params[:organization].present?
      return {}
    end
    params.expect(organization: [
      :name,
      :description,
      environments_attributes: [ [ :id, :name, :_destroy ] ],
      environment_names: [] ])
  end
end
