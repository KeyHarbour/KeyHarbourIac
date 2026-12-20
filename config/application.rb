require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module KeyHarbourIac
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1
    config.i18n.available_locales = %i[en fr]
    config.i18n.default_locale = :fr
    config.i18n.load_path += Dir[Rails.root.join('config', 'locales', '**', '*.{rb,yml}')]
    config.autoload_lib(ignore: %w[assets tasks])
    config.time_zone = "Central Time (US & Canada)"
    config.solid_queue.connects_to = { database: { writing: :queue } }
    config.mission_control.jobs.http_basic_auth_enabled = false

    config.to_prepare do
      Account.include(AccountExtension)
      Organization.include(OrganizationExtension)
      Project.include(ProjectExtension)
      Workspace.include(WorkspaceExtension)
      Statefile.include(StatefileExtension)
    end
  end
end
