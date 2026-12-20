module ProjectExtension
  extend ActiveSupport::Concern

  included do
    after_commit :update_environments
  end

  def description_content
    return description if description && !description.empty?
    "No description provided"
  end

  def update_environments
    self.organization.environments.each do |environment|
      self.environments << environment
    end
  end
end
