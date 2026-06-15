# DynAuth configuration.
#
# DynAuth layers a runtime-toggleable permission system on top of Rolify
# (roles + resource scoping) and Pundit (policy checks). This file is the
# model-agnostic declaration of how your app uses it.
DynAuth.configure do |config|
  # Models declare themselves by attaching a macro (just like Rolify) — there is
  # no list to maintain here and no restart needed when you add one:
  #
  #   class User < ApplicationRecord; dyn_auth_principal; end   # role holder
  #   class Post < ApplicationRecord; dyn_auth_resource;  end   # authorizable
  #
  # These optional overrides only exist for edge cases (e.g. a model you cannot
  # annotate). Normally leave them empty.
  # config.principal_class_names = %w[]
  # config.resource_class_names  = %w[]

  # Optionally remap Pundit query methods to ability names. Anything not listed
  # falls through to its literal name (e.g. `publish?` -> "publish"), so custom
  # controller actions are dynamically authorizable with no extra wiring.
  #
  # config.pundit_action_map["archive?"] = "archive"

  # The ability catalog: the version-controlled source of truth for which
  # operations exist. `DynAuth.seed_abilities!` (run from db/seeds.rb) upserts
  # these into the dyn_auth_abilities table; the admin UI then toggles them
  # per role. Prefer the generators to edit the block below:
  #
  #   bin/rails g dyn_auth:resource Post     # registers read/create/update/destroy
  #   bin/rails g dyn_auth:ability publish --resource Post

  # === dyn_auth:ability generator inserts below ===
  # === dyn_auth:ability generator inserts above ===
end
