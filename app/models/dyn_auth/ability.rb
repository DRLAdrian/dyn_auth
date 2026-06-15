module DynAuth
  # An entry in the operation catalog: "operation X exists, optionally scoped to
  # resource type Y". Catalog only — it does not record who may perform it.
  # The role-to-ability toggle is DynAuth::Permission.
  #
  #   Ability(name: "update", resource_type: "Post")  # update a Post
  #   Ability(name: "read",   resource_type: nil)      # global read
  class Ability < ApplicationRecord
    has_many :permissions, dependent: :destroy

    validates :name, presence: true
    # A given operation appears at most once per resource type (and once
    # globally, where resource_type is nil).
    validates :name, uniqueness: { scope: :resource_type }

    # Abilities that apply to a resource type, including global (nil) ones,
    # ordered so a specific match can be preferred over the global fallback.
    scope :for_resource, ->(type) {
      where(resource_type: [ type.to_s, nil ]).order(Arel.sql("resource_type IS NULL"))
    }

    # The single ability governing `operation` on `resource_type`, preferring a
    # resource-specific row over the global fallback. Returns nil if neither
    # exists (callers treat "no ability" as deny-by-default).
    def self.resolve(operation, resource_type)
      where(name: operation.to_s)
        .where(resource_type: [ resource_type, nil ])
        .order(Arel.sql("resource_type IS NULL"))
        .first
    end
  end
end
