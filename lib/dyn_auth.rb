require "dyn_auth/version"
require "dyn_auth/configuration"
require "dyn_auth/model_macros"
require "dyn_auth/principal"
require "dyn_auth/resource"
require "dyn_auth/engine"

module DynAuth
  class << self
    # The host's configuration. See DynAuth::Configuration.
    def config
      @config ||= Configuration.new
    end

    # Yields the configuration for the host initializer:
    #
    #   DynAuth.configure do |config|
    #     config.principal_class_names = %w[User]
    #   end
    def configure
      yield config if block_given?
      config
    end

    # Test/reset hook.
    def reset_config!
      @config = Configuration.new
    end

    # Bridge the declarative catalog (config.abilities) into the runtime
    # dyn_auth_abilities table. Idempotent: keyed on [name, resource_type], so
    # it is safe to call from db/seeds.rb on every deploy. Updates descriptions
    # but never deletes abilities (an operator may have added some via the UI).
    def seed_abilities!
      config.abilities.map do |attrs|
        ability = DynAuth::Ability.find_or_initialize_by(
          name: attrs[:name], resource_type: attrs[:resource_type]
        )
        ability.description = attrs[:description] if attrs[:description]
        ability.save!
        ability
      end
    end
  end
end
