require "test_helper"

module DynAuth
  class PermissionTest < ActiveSupport::TestCase
    setup do
      @post = Post.create!(title: "Hello")
      @role = Role.create!(name: "editor", resource: @post)
      @ability = Ability.create!(name: "update", resource_type: "Post")
    end

    test "links a role to an ability with an enabled flag" do
      permission = Permission.create!(role: @role, ability: @ability, enabled: true)
      assert permission.enabled?
      assert_equal @role, permission.role
      assert_equal @ability, permission.ability
    end

    test "is unique per role/ability pair" do
      Permission.create!(role: @role, ability: @ability)
      dup = Permission.new(role: @role, ability: @ability)
      assert_not dup.valid?
    end

    test "enabled scope returns only enabled rows" do
      on  = Permission.create!(role: @role, ability: @ability, enabled: true)
      off_role = Role.create!(name: "viewer", resource: @post)
      Permission.create!(role: off_role, ability: @ability, enabled: false)

      assert_equal [ on ], Permission.enabled.to_a
    end

    test "defaults enabled to false" do
      assert_not Permission.create!(role: @role, ability: @ability).enabled?
    end
  end
end
