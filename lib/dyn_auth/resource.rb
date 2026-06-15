module DynAuth
  # Mixed into authorizable resource models via `dyn_auth_resource`.
  #
  # Resource-specific helpers are added in Stage 3. Kept as a concern so the
  # macro in Stage 1 has something coherent to include.
  module Resource
    extend ActiveSupport::Concern
  end
end
