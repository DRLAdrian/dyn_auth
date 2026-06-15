# Rolify's global Role model (what `rails g rolify Role User` produces).
# DynAuth::Permission references this via `belongs_to :role`.
class Role < ApplicationRecord
  has_and_belongs_to_many :users, join_table: :users_roles

  belongs_to :resource,
             polymorphic: true,
             optional: true

  validates :resource_type,
            inclusion: { in: Rolify.resource_types },
            allow_nil: true

  scopify
end
