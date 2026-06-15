module DynAuth
  # Mixed into principal (role-holding) models via `dyn_auth_principal`.
  #
  # The runtime permission check API is added in Stage 3 (PermissionChecker).
  # Kept as a concern so the macro in Stage 1 has something coherent to include.
  module Principal
    extend ActiveSupport::Concern
  end
end
