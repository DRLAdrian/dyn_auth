require "dyn_auth/version"
require "dyn_auth/configuration"
require "dyn_auth/scope_resolver/base"
require "dyn_auth/scope_resolver/rolify_resolver"
require "dyn_auth/scope_resolver/registry"
require "dyn_auth/permission_checker"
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

    # The scope-resolver registry. Lazily seeded with the core RolifyResolver;
    # plugins append more via register_resolver. See DynAuth::ScopeResolver::Base.
    def resolvers
      @resolvers ||= ScopeResolver::Registry.new.register(
        ScopeResolver::RolifyResolver.new
      )
    end

    # Register an additional scope resolver (plugin seam).
    #
    #   DynAuth.register_resolver(MyGroupResolver.new)
    def register_resolver(resolver)
      resolvers.register(resolver)
    end

    # Reset resolvers back to core-only (test hook).
    def reset_resolvers!
      @resolvers = nil
    end

    # The canonical resource-type string an ability is keyed on. Uses base_class
    # so STI subclasses share their parent's abilities. Accepts an instance or
    # a class (class-level checks).
    def resource_type_for(record)
      klass = record.is_a?(Module) ? record : record.class
      klass.respond_to?(:base_class) ? klass.base_class.name : klass.name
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
