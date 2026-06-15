module DynAuth
  # The runtime toggle: a (role, ability) pair with an `enabled` flag. This is
  # the row flipped by the admin UI and consulted by the permission check.
  #
  # `role` is Rolify's global Role model (host app's ::Role), so we reuse
  # Rolify's role storage instead of duplicating it.
  class Permission < ApplicationRecord
    belongs_to :ability, class_name: "DynAuth::Ability"
    belongs_to :role, class_name: "Role"

    validates :role_id, uniqueness: { scope: :ability_id }

    scope :enabled, -> { where(enabled: true) }
  end
end
