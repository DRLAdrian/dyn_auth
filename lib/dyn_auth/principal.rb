module DynAuth
  # Mixed into principal (role-holding) models via `dyn_auth_principal`.
  # Adds the runtime permission check API.
  module Principal
    extend ActiveSupport::Concern

    # Returns true iff some role this principal holds on `record` (per the
    # registered scope resolvers) has `operation` enabled in the permission
    # table. Deny-by-default: unknown ability or no matching role => false.
    #
    #   user.allowed?(:update, post)   # instance-level check
    #   user.allowed?(:create, Post)   # class-level check (index/create style)
    def allowed?(operation, record)
      DynAuth::PermissionChecker.allowed?(self, operation, record)
    end
  end
end
