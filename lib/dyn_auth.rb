require "set"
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

    # --- Self-declaring models -------------------------------------------
    #
    # Models opt in by attaching a macro (dyn_auth_principal / dyn_auth_resource),
    # exactly like Rolify's rolify/resourcify — no initializer list required and
    # no server restart to add one (the macro registers on the next dev reload).
    # The config arrays remain an optional explicit override.

    # Registry of principal model names (Set of strings), survives reloads.
    def principal_registry
      @principal_registry ||= Set.new
    end

    # Registry of resource model names (Set of strings), survives reloads.
    def resource_registry
      @resource_registry ||= Set.new
    end

    # Called by the dyn_auth_principal macro.
    def register_principal(model_name)
      principal_registry << model_name.to_s if model_name
    end

    # Called by the dyn_auth_resource macro.
    def register_resource(model_name)
      resource_registry << model_name.to_s if model_name
    end

    # All known principal models: macro-discovered plus any explicit override.
    def principal_models
      names = principal_registry.to_a | Array(config.principal_class_names)
      names.compact.reject(&:empty?).sort
    end

    # All known resource models: macro-discovered, plus Rolify's resourcified
    # types, plus any explicit override. Used to suggest resource types in the
    # admin UI (as suggestions, not a hard constraint).
    def resource_models
      names = resource_registry.to_a | rolify_resource_types.map(&:to_s) | Array(config.resource_class_names)
      names.compact.reject(&:empty?).sort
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

    private

    def rolify_resource_types
      return [] unless defined?(Rolify) && Rolify.respond_to?(:resource_types)

      Array(Rolify.resource_types)
    rescue StandardError
      []
    end
  end
end
