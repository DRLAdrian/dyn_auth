require "test_helper"

module DynAuth
  class ModelDiscoveryTest < ActiveSupport::TestCase
    test "models register themselves by attaching the macros (no initializer list)" do
      User # ensure loaded (dev loads on reference; prod eager-loads)
      Post

      assert_includes DynAuth.principal_models, "User"
      assert_includes DynAuth.resource_models, "Post"
    end

    test "resource_models includes Rolify's resourcified types" do
      Post
      assert_includes DynAuth.resource_models, "Post"
    end

    test "config arrays still act as an explicit override/supplement" do
      DynAuth.config.resource_class_names = [ "LegacyThing" ]
      assert_includes DynAuth.resource_models, "LegacyThing"
    ensure
      DynAuth.config.resource_class_names = []
    end

    test "anonymous classes do not pollute the registry" do
      before = DynAuth.resource_models
      Class.new(ActiveRecord::Base) { dyn_auth_resource } rescue nil
      assert_equal before, DynAuth.resource_models
    end
  end
end
