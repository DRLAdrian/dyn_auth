DynAuth.configure do |config|
  # No principal/resource lists: User and Post declare themselves via
  # dyn_auth_principal / dyn_auth_resource (see app/models).

  # Catalog of operations DynAuth can toggle for the dummy app's Post resource.
  config.register_crud resource: "Post"
  config.register_ability "publish", resource: "Post",
    description: "Make a post publicly visible"

  # === dyn_auth:ability generator inserts below ===
  # === dyn_auth:ability generator inserts above ===
end
