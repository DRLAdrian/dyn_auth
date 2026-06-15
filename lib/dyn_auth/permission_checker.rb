module DynAuth
  # The core runtime algorithm behind `principal.allowed?(operation, record)`.
  #
  #   1. Resolve the Ability governing (operation, record's resource type),
  #      preferring a resource-specific row over a global one. No ability =>
  #      deny (an operation nobody catalogued is never implicitly allowed).
  #   2. Ask the scope-resolver registry which of the principal's roles are
  #      active on this record (Rolify scoping in core; more via plugins).
  #   3. Allow iff the permission table has that ability enabled for any of
  #      those roles.
  class PermissionChecker
    def self.allowed?(principal, operation, record)
      new(principal, operation, record).allowed?
    end

    def initialize(principal, operation, record)
      @principal = principal
      @operation = operation.to_s
      @record = record
    end

    def allowed?
      return false if @principal.nil? || @record.nil?

      ability = DynAuth::Ability.resolve(@operation, resource_type)
      return false unless ability

      role_ids = DynAuth.resolvers.role_ids_for(@principal, @record)
      return false if role_ids.empty?

      DynAuth::Permission.enabled
        .where(role_id: role_ids, ability_id: ability.id)
        .exists?
    end

    private

    def resource_type
      DynAuth.resource_type_for(@record)
    end
  end
end
