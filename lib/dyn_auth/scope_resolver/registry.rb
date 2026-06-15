module DynAuth
  module ScopeResolver
    # Holds the ordered set of scope resolvers and unions their results.
    # Accessed via DynAuth.resolvers; plugins append via DynAuth.register_resolver.
    class Registry
      def initialize
        @resolvers = []
      end

      attr_reader :resolvers

      def register(resolver)
        @resolvers << resolver
        self
      end

      # Drop all resolvers (test/reset hook). Core re-registers RolifyResolver
      # lazily via DynAuth.resolvers.
      def clear
        @resolvers = []
        self
      end

      # Union of the role ids contributed by every registered resolver.
      def role_ids_for(principal, record)
        @resolvers.flat_map { |resolver| Array(resolver.roles_for(principal, record)) }.uniq
      end
    end
  end
end
