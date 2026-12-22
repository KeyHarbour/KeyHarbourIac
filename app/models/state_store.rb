class StateStore < Statefile
  include Meilisearch::Rails
  attr_accessor :organization_id, :project_id, :environment_names, :environment_ids
  has_one :project, through: :workspace
  has_one :organization, through: :project

  meilisearch do
    attribute :workspace_id, :environment_id, :id, :uuid, :published_at
    add_attribute :project_id do
      workspace&.project&.id
    end
    add_attribute :project_name do
      workspace&.project&.name
    end
    add_attribute :organization_id do
      workspace&.project&.organization.id
    end
    add_attribute :organization_name do
      workspace&.project&.organization.name
    end
    add_attribute :environment_name do
      environment&.name
    end
    add_attribute :environment_id do
      environment&.id
    end

    searchable_attributes [ :workspace_id, :environment_id, :environment_name, :uuid ]
    filterable_attributes [ :organization_id, :project_id, :workspace_id, :environment_id, :environment_name, :id, :uuid ]
    sortable_attributes [ :created_at, :published_at ]
  end

  def remove_resource_by_name(resource_name, type: nil, mode: nil)
    return nil if content.blank?

    state = content.is_a?(Hash) ? deep_copy(content) : JSON.parse(content)
    resources = state["resources"]
    return state unless resources.is_a?(Array)

    state["resources"] = resources.reject do |resource|
      next false unless resource.is_a?(Hash)

      match_name = resource["name"] == resource_name
      match_type = type.nil? || resource["type"] == type
      match_mode = mode.nil? || resource["mode"] == mode

      match_name && match_type && match_mode
    end

    state
  rescue JSON::ParserError
    content
  end

  def parsed_state
    return {} if content.blank?

    @parsed_state ||= content.is_a?(Hash) ? content : JSON.parse(content)
  rescue JSON::ParserError
    {}
  end

  def redact_terraform_state(resource_or_state, mask: "[REDACTED]")
    data = deep_copy(resource_or_state)
    excluded_keys = %w[mode  type name provider]
    data = data.except(*excluded_keys)
    return data unless data.is_a?(Hash)

    Array(data["instances"]).each do |instance|
      next unless instance.is_a?(Hash)

      attributes = instance["attributes"]
      next unless attributes.is_a?(Hash)

      paths = Array(instance["sensitive_attributes"])
      paths.each do |path|
        redact_by_path!(attributes, Array(path), mask: mask)
      end
    end

    redact_outputs!(data["outputs"], mask: mask) if data["outputs"].is_a?(Hash)
    data
  end

  def resources
    parsed_state["resources"]
  end

  # Nombre de blocs de ressources (ex: aws_vpc, aws_subnet...)
  def resources_count
    Array(resources).size
  end

  # Nombre total d'instances déployées (prend en compte count / for_each)
  def instances_count(resource = nil)
    Array(resource || resources).sum do |resource|
      Array(resource["instances"]).size
    end
  end

  private
  def redact_by_path!(target, steps, mask:)
    return if steps.empty? || target.nil?

    step, *rest = steps
    return unless step.is_a?(Hash)

    case step["type"]
    when "get_attr"
      key = step["value"].to_s
      return unless target.is_a?(Hash) && target.key?(key)

      if rest.empty?
        target[key] = mask
      else
        redact_by_path!(target[key], rest, mask: mask)
      end
    when "index"
      idx = step["value"]
      if target.is_a?(Array) && idx.is_a?(Integer)
        if rest.empty?
          target[idx] = mask if idx < target.length
        else
          redact_by_path!(target[idx], rest, mask: mask)
        end
      elsif target.is_a?(Hash)
        key = idx.to_s
        return unless target.key?(key)

        if rest.empty?
          target[key] = mask
        else
          redact_by_path!(target[key], rest, mask: mask)
        end
      end
    end
  end

  def redact_outputs!(outputs, mask:)
    outputs.each_value do |output|
      next unless output.is_a?(Hash) && output["sensitive"] == true && output.key?("value")

      output["value"] = mask
    end
  end

  def deep_copy(obj)
    Marshal.load(Marshal.dump(obj))
  end
end
