module DynAuth
  # Pundit policy backed by the dynamic permission table instead of hardcoded
  # rules. Host policies subclass this and get runtime-toggleable authorization
  # for free:
  #
  #   class PostPolicy < DynAuth::BasePolicy; end
  #
  # Every Pundit query method maps to an ability name (via
  # config.pundit_action_map) and delegates to `user.allowed?(operation, record)`.
  #
  # Custom actions need NO policy code: any `<action>?` not in the map resolves
  # to a same-named ability through method_missing, so a freshly added
  # controller action (e.g. `publish`) becomes dynamically authorized as soon as
  # a matching ability is catalogued. Unknown ability => deny (safe default).
  class BasePolicy
    attr_reader :user, :record

    def initialize(user, record)
      @user = user
      @record = record
    end

    # Standard Pundit query methods.
    %i[index? show? new? create? edit? update? destroy?].each do |query_method|
      define_method(query_method) { dynamic_check(query_method) }
    end

    def respond_to_missing?(name, include_private = false)
      name.to_s.end_with?("?") || super
    end

    # Custom/configurable actions: publish? -> allowed?(:publish, record).
    def method_missing(name, *args)
      return dynamic_check(name) if name.to_s.end_with?("?")

      super
    end

    # Pundit scope seam. Default returns the full scope; dynamic row-level
    # filtering is intentionally left to a future relationship-based plugin,
    # which can subclass and override #resolve without changing core.
    class Scope
      attr_reader :user, :scope

      def initialize(user, scope)
        @user = user
        @scope = scope
      end

      def resolve
        scope.all
      end
    end

    private

    # Translate a Pundit query method into an ability name and run the dynamic
    # check. Returns false for a nil user or a user that is not a principal.
    def dynamic_check(query_method)
      return false unless user.respond_to?(:allowed?)

      key = query_method.to_s
      operation = DynAuth.config.pundit_action_map.fetch(key) { key.chomp("?") }
      user.allowed?(operation, record)
    end
  end
end
