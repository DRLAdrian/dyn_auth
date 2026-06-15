module DynAuth
  module ScopeResolver
    # Contract for a scope resolver — THE core extension seam.
    #
    # A resolver answers exactly one question: "which of this principal's roles
    # are *active* on this record?" and returns their Rolify role ids. The
    # permission check (DynAuth::PermissionChecker) unions the ids from every
    # registered resolver, then asks the permission table whether the requested
    # operation is enabled for any of them.
    #
    # Core ships a single resolver, RolifyResolver (direct Rolify scoping:
    # global, per-class, and per-instance roles). Future plugins add scoping
    # strategies by registering more resolvers — WITHOUT modifying core:
    #
    #   # group-based scoping plugin (NOT implemented here)
    #   class GroupResolver < DynAuth::ScopeResolver::Base
    #     def roles_for(principal, record)
    #       # e.g. roles the principal holds via any group that owns `record`
    #     end
    #   end
    #   DynAuth.register_resolver(GroupResolver.new)
    #
    #   # relationship-based scoping plugin (NOT implemented here)
    #   class RelationshipResolver < DynAuth::ScopeResolver::Base
    #     def roles_for(principal, record)
    #       # e.g. roles implied by principal being `record.author`, etc.
    #     end
    #   end
    #   DynAuth.register_resolver(RelationshipResolver.new)
    #
    # Resolvers must be side-effect free and fast: they run on every check.
    class Base
      # @param principal [Object] the role holder (a dyn_auth_principal model)
      # @param record [Object, Class] the resource instance, or its class for
      #   class-level checks (index/create style)
      # @return [Array<Integer>] Rolify role ids active for principal on record
      def roles_for(principal, record)
        raise NotImplementedError, "#{self.class} must implement #roles_for"
      end
    end
  end
end
