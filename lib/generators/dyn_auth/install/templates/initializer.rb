# DynAuth configuration.
#
# DynAuth layers a runtime-toggleable permission system on top of Rolify
# (roles + resource scoping) and Pundit (policy checks). This file is the
# model-agnostic declaration of how your app uses it.
DynAuth.configure do |config|
  # Models that hold roles (role holders). Add `dyn_auth_principal` to each.
  config.principal_class_names = %w[User]

  # Models that can be authorized. Add `dyn_auth_resource` to each.
  config.resource_class_names = %w[]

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
