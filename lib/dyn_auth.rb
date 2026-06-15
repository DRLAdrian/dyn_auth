require "dyn_auth/version"
require "dyn_auth/configuration"
require "dyn_auth/model_macros"
require "dyn_auth/principal"
require "dyn_auth/resource"
require "dyn_auth/engine"

module DynAuth
  class << self
    # The host's configuration. See DynAuth::Configuration.
    def config
      @config ||= Configuration.new
    end

    # Yields the configuration for the host initializer:
    #
    #   DynAuth.configure do |config|
    #     config.principal_class_names = %w[User]
    #   end
    def configure
      yield config if block_given?
      config
    end

    # Test/reset hook.
    def reset_config!
      @config = Configuration.new
    end
  end
end
