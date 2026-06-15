require "test_helper"

module DynAuth
  class BasePolicyTest < ActiveSupport::TestCase
    setup do
      @user = User.create!(email: "editor@example.com")
      @post = Post.create!(title: "Hello")
      @user.add_role(:editor, @post)
      @role = Role.find_by!(name: "editor", resource: @post)
    end

    def enable(operation)
      ability = Ability.create!(name: operation.to_s, resource_type: "Post")
      Permission.create!(role: @role, ability: ability, enabled: true)
    end

    test "maps update? to the update ability" do
      assert_not PostPolicy.new(@user, @post).update?
      enable(:update)
      assert PostPolicy.new(@user, @post).update?
    end

    test "maps show? to the read ability via the action map" do
      enable(:read)
      assert PostPolicy.new(@user, @post).show?
      assert PostPolicy.new(@user, @post).index?
    end

    test "resolves a custom action to a same-named ability (method_missing)" do
      assert_not PostPolicy.new(@user, @post).publish?
      enable(:publish)
      assert PostPolicy.new(@user, @post).publish?
    end

    test "respects a custom pundit_action_map entry" do
      DynAuth.config.pundit_action_map["archive?"] = "destroy"
      enable(:destroy)
      assert PostPolicy.new(@user, @post).archive?
    ensure
      DynAuth.config.pundit_action_map.delete("archive?")
    end

    test "denies for a nil user" do
      enable(:update)
      assert_not PostPolicy.new(nil, @post).update?
    end

    test "responds to arbitrary query methods" do
      assert_respond_to PostPolicy.new(@user, @post), :anything?
    end
  end
end
