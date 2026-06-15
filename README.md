# DynAuth

Dynamic, role-based authorization for Rails — built on **[Rolify](https://github.com/RolifyCommunity/rolify)** (role assignment + resource scoping) and **[Pundit](https://github.com/varvet/pundit)** (policy checks), with a layer on top where permissions are **toggled at runtime through an admin UI** instead of hardcoded in policy methods.

The core idea:

- **Rolify** owns *roles* and *who has them* (the `roles` / `users_roles` tables). DynAuth reuses these — it does not duplicate role storage.
- **DynAuth::Ability** is a *catalog of operations* (`read`, `create`, `update`, `destroy`, or anything custom like `publish`), optionally scoped per resource type.
- **DynAuth::Permission** is the *toggle*: a `(role, ability, enabled)` row. This is what the admin UI flips.
- **Pundit** policies subclass `DynAuth::BasePolicy`, which consults the permission table instead of static rules.

Group-based and relationship-based scoping are **not** built in, but there are clean extension points (a scope-resolver registry) for adding them later as plugins without modifying core.

## Installation

Add to your Gemfile and bundle:

```ruby
gem "dyn_auth"
```

Then run the installer (pass your role-holding model; defaults to `User`):

```bash
bin/rails g dyn_auth:install User
```

This copies `config/initializers/dyn_auth.rb`, runs Rolify's generator (creating the `Role` model + roles tables), installs the DynAuth migrations, and adds `DynAuth.seed_abilities!` to `db/seeds.rb`.

```bash
bin/rails db:migrate
```

## Configuration (model-agnostic)

DynAuth never hardcodes `User` or `Post`. Models **declare themselves** by attaching a macro — exactly like Rolify's `rolify`/`resourcify`. There is no model list to maintain in the initializer, and adding one needs **no server restart** (the macro registers on the next code reload):

```ruby
class User < ApplicationRecord
  dyn_auth_principal   # role holder: Rolify's `rolify` + the `allowed?` API
end

class Post < ApplicationRecord
  dyn_auth_resource    # authorizable: Rolify's `resourcify` for instance scoping
end
```

`DynAuth.principal_models` and `DynAuth.resource_models` are derived from these macros (the admin UI uses them to suggest resource types). The initializer only holds the ability catalog and a few optional knobs:

```ruby
# config/initializers/dyn_auth.rb
DynAuth.configure do |config|
  # The ability catalog — the version-controlled source of truth.
  config.register_crud resource: "Post"                       # read/create/update/destroy
  config.register_ability "publish", resource: "Post"          # a custom operation
  # config.register_ability "read"                              # a global ability

  # Secure the admin UI (it is NOT secured by default):
  # config.admin_authorizer = -> { head :forbidden unless current_user&.admin? }

  # Optional: explicitly list models you can't annotate with a macro. Normally
  # unnecessary — prefer the macros above.
  # config.principal_class_names = %w[]
  # config.resource_class_names  = %w[]

  # === dyn_auth:ability generator inserts below ===
  # === dyn_auth:ability generator inserts above ===
end
```

Sync the catalog into the database (idempotent — safe to run on every deploy):

```bash
bin/rails dyn_auth:seed_abilities   # or: bin/rails db:seed
```

## The permission check API

```ruby
user.allowed?(:update, post)   # instance-level
user.allowed?(:create, Post)   # class-level (index/create style)
```

`allowed?(operation, record)`:

1. Resolves the `Ability` governing `(operation, record's resource type)`, preferring a resource-specific row over a global one. **No ability → deny** (an operation nobody catalogued is never implicitly allowed).
2. Asks the scope-resolver registry which of the principal's roles are *active* on `record` (in core: Rolify's global, per-class, and per-instance roles).
3. Returns true iff the permission table has that ability **enabled** for any of those roles.

### Pundit integration

Subclass `DynAuth::BasePolicy` and you get dynamic, toggleable authorization with no rules to write:

```ruby
class PostPolicy < DynAuth::BasePolicy
end
```

```ruby
# in a controller
def update
  @post = Post.find(params[:id])
  authorize @post          # → PostPolicy#update? → user.allowed?(:update, @post)
end
```

Standard Pundit queries map through `config.pundit_action_map` (`show?`→`read`, `update?`→`update`, …). **Custom actions need no policy code**: any `<action>?` not in the map resolves to a same-named ability via `method_missing`, so a freshly added `publish` action is governed as soon as a `publish` ability exists.

## Adding a new action to dynamic auth

Say you add a `publish` action to `PostsController`. To make it toggleable:

```bash
bin/rails g dyn_auth:ability publish --resource Post --policy
bin/rails dyn_auth:seed_abilities
```

The generator registers the ability in the initializer (version-controlled), optionally adds a policy method, and the action is now toggleable per role in the admin UI. You can also register abilities ad-hoc straight from the admin UI's "New ability" form.

To wire a whole resource (model macro + CRUD abilities + policy) at once:

```bash
bin/rails g dyn_auth:resource Post
```

## Admin UI

Mount the engine and visit it:

```ruby
# config/routes.rb
mount DynAuth::Engine => "/dyn_auth"
```

- `/dyn_auth/roles` — list roles; drill into one for a per-role ability toggle matrix.
- `/dyn_auth/abilities` — the catalog; register or remove operations at runtime.

The UI is plain ERB + Tailwind (CDN, no build step). **It is not secured by default** — set `config.admin_authorizer` (run as a `before_action` in controller context) or reopen `DynAuth::ApplicationController` to lock it down.

## Extending later (plugin seams)

DynAuth's scoping is pluggable. A **scope resolver** answers one question: *"which of this principal's roles are active on this record?"* and returns their Rolify role ids. The permission check unions the ids from every registered resolver.

Core ships one resolver (`RolifyResolver`). Add more **without modifying core**:

```ruby
# A future group-based scoping plugin (not included)
class GroupResolver < DynAuth::ScopeResolver::Base
  def roles_for(principal, record)
    # e.g. role ids the principal holds via any group that owns `record`
  end
end
DynAuth.register_resolver(GroupResolver.new)
```

The same seam supports relationship-based scoping (e.g. "the author of this record"). Pundit's `Scope` (for query filtering) is likewise left overridable for a future relationship plugin. See `DynAuth::ScopeResolver::Base` for the full contract.

## Development

```bash
bin/test       # run the test suite against test/dummy
bin/rubocop    # lint
```

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
