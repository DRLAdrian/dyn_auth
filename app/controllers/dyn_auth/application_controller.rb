module DynAuth
  # Base controller for the admin UI. Engine-local so it never inherits the
  # host's ApplicationController filters.
  class ApplicationController < ActionController::Base
    protect_from_forgery with: :exception
    layout "dyn_auth/application"

    before_action :dyn_auth_authorize_admin!

    private

    # SEAM: secure the admin UI here. The engine ships this permissive so it
    # mounts and works in development out of the box — it is intentionally NOT
    # secure by default. Lock it down in the host via config.admin_authorizer
    # (run below in controller context) or by reopening this controller.
    def dyn_auth_authorize_admin!
      authorizer = DynAuth.config.admin_authorizer
      instance_exec(&authorizer) if authorizer
    end
  end
end
