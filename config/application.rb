require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module BioportalWebUi
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    # permitted locales available for the application
    config.i18n.available_locales = [:en, :fr, :pt, :it, :de]
    config.i18n.default_locale = :en


    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    config.exceptions_app = self.routes

    config.autoload_paths += %W[#{config.root}/app/lib/kgcl]
    config.autoload_paths += %W[#{config.root}/app/lib/flipper]
 
    config.settings = config_for :settings
    # Initialize configuration for KGCL change request functionality.
    config.change_request = config_for :change_request

    config.generators.template_engine = :haml
    config.generators.test_framework  =  nil

    # Set the default layout to app/views/layouts/component_preview.html.erb
    config.view_component.previews.default_layout = "component_preview"
  end
end
