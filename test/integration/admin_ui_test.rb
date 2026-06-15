require "test_helper"

class AdminUiTest < ActionDispatch::IntegrationTest
  setup do
    DynAuth.seed_abilities!
    @user = User.create!(email: "editor@example.com")
    @post = Post.create!(title: "Hello")
    @user.add_role(:editor, @post)
    @role = Role.find_by!(name: "editor", resource: @post)
  end

  test "lists roles" do
    get "/dyn_auth/roles"
    assert_response :success
    assert_select "h1", text: "Roles"
    assert_match "editor", @response.body
  end

  test "lists abilities" do
    get "/dyn_auth/abilities"
    assert_response :success
    assert_match "update", @response.body
    assert_match "publish", @response.body
  end

  test "toggling a permission on enables it for the role" do
    update = DynAuth::Ability.find_by!(name: "update", resource_type: "Post")

    assert_not @user.allowed?(:update, @post)

    patch "/dyn_auth/roles/#{@role.id}/permissions",
          params: { enabled_ability_ids: [ update.id ] }
    assert_redirected_to "/dyn_auth/roles/#{@role.id}"

    assert DynAuth::Permission.enabled.exists?(role: @role, ability: update)
    assert @user.allowed?(:update, @post)
  end

  test "submitting an empty matrix disables previously enabled abilities" do
    update = DynAuth::Ability.find_by!(name: "update", resource_type: "Post")
    DynAuth::Permission.create!(role: @role, ability: update, enabled: true)
    assert @user.allowed?(:update, @post)

    patch "/dyn_auth/roles/#{@role.id}/permissions", params: {}
    assert_not @user.allowed?(:update, @post)
  end

  test "registering a new ability from the UI makes it toggleable" do
    assert_difference -> { DynAuth::Ability.count }, 1 do
      post "/dyn_auth/abilities",
           params: { ability: { name: "archive", resource_type: "Post" } }
    end
    assert_redirected_to "/dyn_auth/abilities"
    assert DynAuth::Ability.exists?(name: "archive", resource_type: "Post")
  end

  test "removing an ability deletes it and its permissions" do
    update = DynAuth::Ability.find_by!(name: "update", resource_type: "Post")
    DynAuth::Permission.create!(role: @role, ability: update, enabled: true)

    assert_difference -> { DynAuth::Permission.count }, -1 do
      delete "/dyn_auth/abilities/#{update.id}"
    end
    assert_not DynAuth::Ability.exists?(update.id)
  end
end
