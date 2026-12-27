require 'rails'
require 'active_support/core_ext/module/attribute_accessors'
require 'active_support/lazy_load_hooks'

require 'db_mailer_rails/railtie' if defined?(Rails::Railtie)

module DbMailerRails
  # Loaded on first use, so that the gem does not load ActionMailer and ActionView
  # before the application is configured
  autoload :Base, 'db_mailer_rails/base'
  autoload :Helper, 'db_mailer_rails/helper'
  autoload :Replacer, 'db_mailer_rails/replacer'
  autoload :TemplateFinder, 'db_mailer_rails/template_finder'

  # Template class
  mattr_accessor :template_model_class
  @@template_model_class = 'DbMailerTemplate'

  # Sync file
  mattr_accessor :sync_file_path
  @@sync_file_path = 'config/db_mailer_templates.yml'

  def self.setup
    yield self
  end
end

ActiveSupport.on_load(:action_view) { include DbMailerRails::Helper }
