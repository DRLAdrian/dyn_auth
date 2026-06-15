module DynAuth
  # Model-agnostic configuration for the host app.
  #
  # The host declares which of its models act as *principals* (role holders)
  # and which act as *resources* (authorizable subjects), and registers the
  # catalog of abilities (operations) it wants to be able to toggle.
  #
  # Class names are stored as strings, never constants, so configuration can be
  # read at boot without forcing the host's models to autoload, and so it stays
  # correct across code reloads in development.
  #
  #   DynAuth.configure do |config|
  #     config.principal_class_names = %w[User]
  #     config.resource_class_names  = %w[Post]
  #     config.register_crud resource: "Post"
  #     config.register_ability "publish", resource: "Post"
  #   end
  class Configuration
    # Array<String> of model names that hold roles (e.g. %w[User Account]).
    attr_accessor :principal_class_names

    # Array<String> of model names that can be authorized (e.g. %w[Post]).
    attr_accessor :resource_class_names

    # Maps Pundit query methods to canonical ability names. Any query method
    # not listed here falls through to its literal name (e.g. `publish?` ->
    # "publish"), which is what makes custom controller actions dynamically
    # authorizable without extra wiring. See DynAuth::BasePolicy.
    attr_accessor :pundit_action_map

    # Optional callable run as a before_action on every admin UI request, in the
    # controller's context (so `current_user`, `redirect_to`, `head` are all
    # available). The admin UI is NOT secured by default — set this to lock it
    # down, e.g.:
    #
    #   config.admin_authorizer = -> { head :forbidden unless current_user&.admin? }
    attr_accessor :admin_authorizer

    # The default CRUD operations registered by `register_crud`.
    DEFAULT_CRUD = %w[read create update destroy].freeze

    def initialize
      @principal_class_names = []
      @resource_class_names  = []
      @pundit_action_map = {
        "index?"   => "read",
        "show?"    => "read",
        "new?"     => "create",
        "create?"  => "create",
        "edit?"    => "update",
        "update?"  => "update",
        "destroy?" => "destroy"
      }
      @abilities = {}
      @admin_authorizer = nil
    end

    # The declarative ability catalog: the version-controlled source of truth
    # for *which abilities exist*. Distinct from the runtime DB toggle
    # (DynAuth::Permission), which records *which are enabled per role*.
    #
    # Returns an array of frozen hashes: { name:, resource_type:, description: }.
    def abilities
      @abilities.values
    end

    # Register a single ability in the catalog. Idempotent: registering the
    # same (name, resource) twice just updates the description.
    #
    #   config.register_ability "publish", resource: "Post", description: "..."
    #   config.register_ability "read"     # global ability (no resource type)
    def register_ability(name, resource: nil, description: nil)
      name = name.to_s
      resource = resource&.to_s
      @abilities[[ name, resource ]] = {
        name: name,
        resource_type: resource,
        description: description
      }.freeze
      self
    end

    # Register the default CRUD operations for a resource in one call.
    def register_crud(resource:, operations: DEFAULT_CRUD)
      operations.each { |op| register_ability(op, resource: resource) }
      self
    end
  end
end
