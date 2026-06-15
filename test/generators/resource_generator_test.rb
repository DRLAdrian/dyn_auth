require "test_helper"
require "rails/generators/test_case"
require "generators/dyn_auth/resource/resource_generator"

class ResourceGeneratorTest < Rails::Generators::TestCase
  tests DynAuth::Generators::ResourceGenerator
  destination File.expand_path("../../tmp/generators", __dir__)
  setup :prepare_destination

  INITIALIZER = "config/initializers/dyn_auth.rb".freeze

  setup do
    mkdir_p File.join(destination_root, "config/initializers")
    File.write(File.join(destination_root, INITIALIZER), <<~RUBY)
      DynAuth.configure do |config|
        # === dyn_auth:ability generator inserts below ===
        # === dyn_auth:ability generator inserts above ===
      end
    RUBY
    mkdir_p File.join(destination_root, "app/models")
    File.write(File.join(destination_root, "app/models/post.rb"),
               "class Post < ApplicationRecord\nend\n")
  end

  test "adds the dyn_auth_resource macro to the model" do
    run_generator [ "Post" ]
    assert_file "app/models/post.rb", /dyn_auth_resource/
  end

  test "registers CRUD abilities in the initializer" do
    run_generator [ "Post" ]
    assert_file INITIALIZER, /config\.register_crud resource: "Post"/
  end

  test "generates a policy subclassing BasePolicy" do
    run_generator [ "Post" ]
    assert_file "app/policies/post_policy.rb", /class PostPolicy < DynAuth::BasePolicy/
  end
end
