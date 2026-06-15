# The runtime toggle: links a Rolify role to a DynAuth ability with an
# `enabled` flag. This is the row the admin UI flips on and off. We reuse
# Rolify's `roles` table (role_id) rather than duplicating role storage.
#
# No DB-level foreign key to `roles` on purpose: the roles table is created by
# the host's Rolify migration, whose ordering relative to this one varies
# between host apps. The association is enforced at the model layer via
# `belongs_to :role`. The FK to dyn_auth_abilities is safe (same engine).
class CreateDynAuthPermissions < ActiveRecord::Migration[8.1]
  def change
    create_table :dyn_auth_permissions do |t|
      t.bigint :role_id, null: false
      t.references :ability, null: false,
        foreign_key: { to_table: :dyn_auth_abilities }
      t.boolean :enabled, null: false, default: false

      t.timestamps
    end

    add_index :dyn_auth_permissions, :role_id
    add_index :dyn_auth_permissions, [ :role_id, :ability_id ], unique: true,
      name: "index_dyn_auth_permissions_on_role_and_ability"
  end
end
