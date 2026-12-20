module OrganizationExtension
  extend ActiveSupport::Concern

  included do
    meilisearch do
      add_attribute :id
      add_attribute :name
      add_attribute :uuid
      add_attribute :description
      add_attribute :status
      add_attribute :account_id
      add_attribute :environment_names do
        environments.pluck(:name)
      end

      add_attribute :environment_ids do
        environments.pluck(:id)
      end

      searchable_attributes [ :name, :uuid, :description, :status, :account_id, :environment_names ]
      filterable_attributes [ :name, :uuid, :description, :status, :account_id, :environment_names, :environment_ids ]
    end

    validate :must_have_at_least_one_environment
    attribute :environment_names, default: -> { [] }
  end

  def description_content
    return description if description && !description.empty?
    "No description provided"
  end

  def must_have_at_least_one_environment
    # On compte uniquement les environnements qui ne sont pas marqués pour suppression
    active_environments = environments.reject(&:marked_for_destruction?)

    if active_environments.empty?
      errors.add(:environments, :blank, message: "doit contenir au moins un environnement")
    end
  end
end
