module AccountExtension
  extend ActiveSupport::Concern

  included do
    validates :first_name, presence: true
    validates :last_name, presence: true

    before_validation :sync_name
  end

  def full_name
    "#{first_name} #{last_name}"
  end

  def add_environments(result, workspace)
    workspace.environments.each do |environment|
      state_store = workspace.state_stores.where(environment: environment).order(published_at: :desc).last
      result << {
        id: "statefile-#{state_store&.id || workspace.id}",
        parent_id: "wks-#{workspace.id}",
        name: environment.name,
        last_update: state_store ? state_store&.published_at.strftime("%d/%m/%Y %H:%M:%S") : ''
      }
    end
    result
  end

  def add_workspaces(result, project)
    project.workspaces.each do |workspace|
      result << {
        id: "wks-#{workspace.id}",
        parent_id: "prj-#{project.id}",
        name: "Wks: #{workspace.name}"
      }
      result = add_environments(result, workspace)
    end
    result
  end

  def add_projects(result, organization)
    organization.projects.each do |project|
      result << {
        id: "prj-#{project.id}",
        parent_id: "org-#{organization.id}",
        name: "Prj: #{project.name}"
      }
      result = add_workspaces(result, project)
    end
    result
  end

  def as_d3
    result = [ { id: "account-#{id}", parent_id: nil, name: "Account" } ]
    organizations.each do |organization|
      result << {
        id: "org-#{organization.id}",
        parent_id: "account-#{id}",
        name: "Org: #{organization.name}"
      }
      result = add_projects(result, organization)
    end
    result
  end

  private

  def sync_name
    self.name = "None"
    self.billing_contact = "#{User.count}" + self.billing_contact
  end
end
