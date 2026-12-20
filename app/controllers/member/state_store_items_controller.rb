class Member::StateStoreItemsController < ApplicationController
  before_action :set_items, only: [ :index ]
  before_action :set_item, only: %i[ pin copy show destroy remove ]

  def index
    @items = datum.all.order(published_at: :desc)
  end

  def pin
    @item.update(published_at: DateTime.now)
    redirect_to back_path
  end

  def copy
    retries = 0
    begin
      copy = @item.dup
      copy.uuid = next_copy_uuid(@item.uuid, @item.class)
      copy.published_at = copy.published_at&.advance(seconds: -1)
      copy.save!
    rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid
      retries += 1
      raise if retries >= 5
      retry
    end
    redirect_to back_path
  end

  def back_path
    member_state_store_items_path(workspace: @workspace, environment: @environment)
  end

  def remove
    logger.debug @item.content.to_yaml
    updated_state = @item.remove_resource_by_name(params[:resource_name])
    logger.debug
    @item.update!(content: JSON.pretty_generate(updated_state))
    redirect_to back_path
  end

  private

  def datum_name
    t('.statefiles')
  end

  def next_copy_uuid(source_uuid, model = @item.class)
    base_uuid = source_uuid.sub(/\s*\(copie(?:\s+\d+)?\)\z/, "")
    first_copy = "#{base_uuid} (copie)"

    relation = model.unscoped
    return first_copy unless relation.exists?(uuid: first_copy)

    escaped_base = ActiveRecord::Base.sanitize_sql_like(base_uuid)
    pattern = /\A#{Regexp.escape(base_uuid)} \(copie (\d+)\)\z/

    existing_numbers = relation
      .where("uuid LIKE ?", "#{escaped_base} (copie %)")
      .pluck(:uuid)
      .filter_map { |u| u.match(pattern)&.captures&.first&.to_i }

    next_number = (existing_numbers.max || 1) + 1
    "#{base_uuid} (copie #{next_number})"
  end

  def datum
    StateStore.where(workspace: @workspace, environment: @environment)
  end

  def set_item
    @item = StateStore.find(params[:id])

    @workspace = @item.workspace
    @environment = @item.environment
  end

  def set_items
    @workspace = Workspace.find(params[:workspace_id])
    @environment = Environment.find(params[:environment_id])
  end
end
