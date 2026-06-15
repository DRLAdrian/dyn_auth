module DynAuth
  # Mixed into authorizable resource models via `dyn_auth_resource`.
  # Exposes the canonical resource-type string DynAuth keys abilities on (the
  # base class name, so STI subclasses share their parent's abilities).
  module Resource
    extend ActiveSupport::Concern

    class_methods do
      def dyn_auth_resource_type
        DynAuth.resource_type_for(self)
      end
    end

    def dyn_auth_resource_type
      DynAuth.resource_type_for(self)
    end
  end
end
