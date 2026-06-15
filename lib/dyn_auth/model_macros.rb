module DynAuth
  # Class-level macros mixed into ActiveRecord::Base by the engine.
  #
  # They are intentionally model-agnostic: the host opts a model in by name,
  # so DynAuth never hardcodes `User` or `Post`.
  #
  #   class User < ApplicationRecord
  #     dyn_auth_principal   # role holder: gains `allowed?(operation, record)`
  #   end
  #
  #   class Post < ApplicationRecord
  #     dyn_auth_resource    # authorizable subject: gains resource scoping
  #   end
  module ModelMacros
    # Declares this model a principal (role holder). Wires up Rolify's `rolify`
    # (unless already present) and the DynAuth::Principal runtime check API.
    # The model registers itself, so no initializer entry is needed.
    def dyn_auth_principal(**rolify_options)
      rolify(**rolify_options) unless respond_to?(:roles)
      include DynAuth::Principal
      DynAuth.register_principal(name)
    end

    # Declares this model an authorizable resource. Wires up Rolify's
    # `resourcify` (so roles can be scoped to instances of this model) and the
    # DynAuth::Resource helpers. The model registers itself, so no initializer
    # entry is needed.
    def dyn_auth_resource(**resourcify_options)
      resourcify(**resourcify_options) unless respond_to?(:resource_types)
      include DynAuth::Resource
      DynAuth.register_resource(name)
    end
  end
end
