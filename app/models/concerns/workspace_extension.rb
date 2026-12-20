module WorkspaceExtension
  extend ActiveSupport::Concern

  included do
    has_many :state_stores, dependent: :destroy
    meilisearch do
      attribute :name, :uuid, :status, :project_id, :id, :created_at
      add_attribute :organization_id do
        project&.organization.id
      end

      searchable_attributes [ :name, :uuid, :project_id, :organization_id ]
      filterable_attributes [ :name, :uuid, :status, :project_id, :organization_id, :id ]
      sortable_attributes [ :created_at ]
    end

    after_commit :create_initial_statefile
  end

  def tf_backend_code(env_name, token)
    <<~HCL.chomp
    terraform {
      backend "http" {
        address = "https://#{ENV['HOST']}/statefiles/v1/#{uuid}/#{env_name.downcase}"
        lock_address = "https://#{ENV['HOST']}/statefiles/v1/#{uuid}/#{env_name.downcase}"
        unlock_address = "https://#{ENV['HOST']}/statefiles/v1/#{uuid}/#{env_name.downcase}"
        username = "token"
        password = "#{token}"
        lock_method = "PUT"
        unlock_method = "DELETE"
        # skip_cert_verification = true # For dev and test only you can skip
      }
    }
    HCL
  end

  def create_initial_statefile
    self.environments.each do |environment|
      next if self.state_stores.where(environment: environment).count > 0

      state_store = self.state_stores.create(environment: environment, content: '{}')
    end
  end
end
