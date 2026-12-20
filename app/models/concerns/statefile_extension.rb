module StatefileExtension
  extend ActiveSupport::Concern

  included do
    has_one :project, through: :workspace
    has_one :organization, through: :project
  end

  def environment_id=(value)
    # if value.present? && !value.to_s.match?(/\A\d+\z/)
    #   new_project = Project.create!(name: value.strip, organization: Current.organizations.first)
    #   super(new_project.id)
    # else
    #   super(value)
    # end
  end
end
