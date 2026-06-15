module DynAuth
  module ScopeResolver
    # The core resolver: direct Rolify scoping, no duplication of Rolify state.
    #
    # Returns the ids of the principal's roles that apply to `record`:
    #   * global roles            (resource_type NULL, resource_id NULL)
    #   * class-scoped roles      (resource_type = Klass, resource_id NULL)
    #   * instance-scoped roles   (resource_type = Klass, resource_id = record.id)
    #
    # For class-level checks (record is a Class), resource_id is nil so only the
    # global and class-scoped roles match — which is the desired behaviour for
    # index/create style authorization.
    class RolifyResolver < Base
      def roles_for(principal, record)
        return [] unless principal.respond_to?(:roles)

        resource_type = DynAuth.resource_type_for(record)
        resource_id = record.is_a?(Module) ? nil : record.try(:id)

        principal.roles.where(
          "(resource_type IS NULL AND resource_id IS NULL) " \
          "OR (resource_type = :rt AND resource_id IS NULL) " \
          "OR (resource_type = :rt AND resource_id = :rid)",
          rt: resource_type, rid: resource_id
        ).pluck(:id)
      end
    end
  end
end
