require "test_helper"
require "rails/generators/test_case"
require "generators/dyn_auth/ability/ability_generator"

class AbilityGeneratorTest < Rails::Generators::TestCase
  tests DynAuth::Generators::AbilityGenerator
  destination File.expand_path("../../tmp/generators", __dir__)
  setup :prepare_destination

  INITIALIZER = "config/initializers/dyn_auth.rb".freeze

  def write_initializer(extra = "")
    mkdir_p File.join(destination_root, "config/initializers")
    File.write(File.join(destination_root, INITIALIZER), <<~RUBY)
      DynAuth.configure do |config|
        # === dyn_auth:ability generator inserts below ===
      #{extra}  # === dyn_auth:ability generator inserts above ===
      end
    RUBY
  end

  test "injects a register_ability line at the marker" do
    write_initializer
    run_generator [ "publish", "--resource", "Post" ]
    assert_file INITIALIZER, /config\.register_ability "publish", resource: "Post"/
  end

  test "is idempotent" do
    write_initializer("  config.register_ability \"publish\", resource: \"Post\"\n")
    run_generator [ "publish", "--resource", "Post" ]
    contents = File.read(File.join(destination_root, INITIALIZER))
    assert_equal 1, contents.scan(/register_ability "publish", resource: "Post"/).size
  end

  test "supports a global ability without a resource" do
    write_initializer
    run_generator [ "read" ]
    assert_file INITIALIZER, /config\.register_ability "read"\n/
  end

  test "adds a policy method with --policy" do
    write_initializer
    mkdir_p File.join(destination_root, "app/policies")
    File.write(File.join(destination_root, "app/policies/post_policy.rb"),
               "class PostPolicy < DynAuth::BasePolicy\nend\n")

    run_generator [ "publish", "--resource", "Post", "--policy" ]
    assert_file "app/policies/post_policy.rb", /def publish\?/
    assert_file "app/policies/post_policy.rb", /user\.allowed\?\(:publish, record\)/
  end
end
