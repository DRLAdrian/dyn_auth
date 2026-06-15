# Authorizable resource. `dyn_auth_resource` wires up Rolify's `resourcify` so
# roles can be scoped to individual posts (e.g. "editor of this post").
class Post < ApplicationRecord
  dyn_auth_resource

  belongs_to :author, class_name: "User", optional: true
end
