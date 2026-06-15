require "rails/engine"
require "rolify"
require "pundit"

module DynAuth
  # The mountable engine. `isolate_namespace` keeps DynAuth's controllers,
  # models, routes and helpers inside the DynAuth:: namespace so the engine can
  # be mounted into any host app without colliding with its classes.
  class Engine < ::Rails::Engine
    isolate_namespace DynAuth

    # Keep generators quiet/predictable for host apps.
    config.generators do |g|
      g.test_framework :test_unit, fixture: false
      g.assets false
      g.helper false
    end

    # Mix the `dyn_auth_principal` / `dyn_auth_resource` macros into every
    # ActiveRecord model. Done via on_load so we never force AR to boot early
    # and so it survives code reloading in development.
    initializer "dyn_auth.model_macros" do
      ActiveSupport.on_load(:active_record) do
        extend DynAuth::ModelMacros
      end
    end
  end
end
