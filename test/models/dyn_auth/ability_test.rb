require "test_helper"

module DynAuth
  class AbilityTest < ActiveSupport::TestCase
    test "requires a name" do
      assert_not Ability.new(resource_type: "Post").valid?
    end

    test "name is unique per resource type but reusable across them" do
      Ability.create!(name: "update", resource_type: "Post")
      dup = Ability.new(name: "update", resource_type: "Post")
      assert_not dup.valid?

      assert Ability.new(name: "update", resource_type: "Comment").valid?
      assert Ability.new(name: "update", resource_type: nil).valid?
    end

    test "resolve prefers a resource-specific ability over the global fallback" do
      global   = Ability.create!(name: "read", resource_type: nil)
      specific = Ability.create!(name: "read", resource_type: "Post")

      assert_equal specific, Ability.resolve("read", "Post")
      assert_equal global, Ability.resolve("read", "Comment")
    end

    test "resolve returns nil when no ability exists" do
      assert_nil Ability.resolve("update", "Post")
    end
  end
end
