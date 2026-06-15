require "test_helper"

module DynAuth
  class PermissionCheckerTest < ActiveSupport::TestCase
    setup do
      @user = User.create!(email: "editor@example.com")
      @post = Post.create!(title: "Hello")
      @update = Ability.create!(name: "update", resource_type: "Post")
    end

    teardown { DynAuth.reset_resolvers! }

    test "denies when the principal holds no role on the record" do
      assert_not @user.allowed?(:update, @post)
    end

    test "denies when the role has the ability but it is disabled" do
      @user.add_role(:editor, @post)
      role = Role.find_by!(name: "editor", resource: @post)
      Permission.create!(role: role, ability: @update, enabled: false)

      assert_not @user.allowed?(:update, @post)
    end

    test "allows when an instance-scoped role has the ability enabled" do
      @user.add_role(:editor, @post)
      role = Role.find_by!(name: "editor", resource: @post)
      Permission.create!(role: role, ability: @update, enabled: true)

      assert @user.allowed?(:update, @post)
    end

    test "toggling the permission flips the result" do
      @user.add_role(:editor, @post)
      role = Role.find_by!(name: "editor", resource: @post)
      permission = Permission.create!(role: role, ability: @update, enabled: true)

      assert @user.allowed?(:update, @post)
      permission.update!(enabled: false)
      assert_not @user.allowed?(:update, @post)
    end

    test "an instance-scoped role does not leak to other records" do
      other = Post.create!(title: "Other")
      @user.add_role(:editor, @post)
      role = Role.find_by!(name: "editor", resource: @post)
      Permission.create!(role: role, ability: @update, enabled: true)

      assert @user.allowed?(:update, @post)
      assert_not @user.allowed?(:update, other)
    end

    test "a global role grants the ability everywhere" do
      @user.add_role(:admin) # global, no resource
      role = Role.find_by!(name: "admin", resource_type: nil)
      Permission.create!(role: role, ability: @update, enabled: true)

      assert @user.allowed?(:update, @post)
      assert @user.allowed?(:update, Post.create!(title: "Another"))
    end

    test "denies an operation that has no ability catalogued" do
      @user.add_role(:editor, @post)
      role = Role.find_by!(name: "editor", resource: @post)
      Permission.create!(role: role, ability: @update, enabled: true)

      assert_not @user.allowed?(:publish, @post) # no 'publish' ability exists
    end

    test "registered plugin resolvers contribute roles (extension seam)" do
      # A custom resolver that grants the post's author the editor role,
      # without the user being assigned that role via Rolify directly.
      author = User.create!(email: "author@example.com")
      post = Post.create!(title: "Owned", author: author)
      role = Role.create!(name: "owner", resource: post)
      Permission.create!(role: role, ability: @update, enabled: true)

      assert_not author.allowed?(:update, post) # no resolver knows about ownership yet

      relationship_resolver = Class.new(DynAuth::ScopeResolver::Base) do
        define_method(:roles_for) do |principal, record|
          if record.respond_to?(:author) && record.author == principal
            [ role.id ]
          else
            []
          end
        end
      end.new
      DynAuth.register_resolver(relationship_resolver)

      assert author.allowed?(:update, post)
    end
  end
end
