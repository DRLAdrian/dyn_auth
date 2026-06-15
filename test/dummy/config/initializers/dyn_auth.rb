DynAuth.configure do |config|
  config.principal_class_names = %w[User]
  config.resource_class_names  = %w[Post]

  # Catalog of operations DynAuth can toggle for the dummy app's Post resource.
  config.register_crud resource: "Post"
  config.register_ability "publish", resource: "Post",
    description: "Make a post publicly visible"

  # === dyn_auth:ability generator inserts below ===
  # === dyn_auth:ability generator inserts above ===
end
