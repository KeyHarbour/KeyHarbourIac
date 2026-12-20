class UserRegistration
  def initialize(user, account)
    @user = user
    @account = account
    assign_account
    workspace
  end

  def assign_account
    return if @account.account_users.where(user: @user).count > 0

    @account.account_users.create(user: @user, role: Role.find_by(name: "Owner"))
  end

  def organization
    return @account.organizations.first if @account.organizations.count > 0

    @account.organizations.create(name: "Default", uuid: SecureRandom.uuid)
  end

  def environment
    return organization.environments.first if organization.environments.count > 0

    organization.environments.create(name: "Production", active: true)
  end

  def project
    return @account.projects.first if @account.projects.count > 0

    project = organization.projects.create(name: "Default", uuid: SecureRandom.uuid)
    project.environments << environment

    project
  end

  def workspace
    return project.workspaces.first if project.workspaces.count > 0

    workspace = project.workspaces.create(name: "Default", uuid: SecureRandom.uuid)
  end
end
