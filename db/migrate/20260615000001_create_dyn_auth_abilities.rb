# The catalog of operations that *can* be authorized. A row here means "this
# operation exists" — it says nothing about who is allowed to do it. The
# role-to-ability toggle lives in dyn_auth_permissions.
class CreateDynAuthAbilities < ActiveRecord::Migration[8.1]
  def change
    create_table :dyn_auth_abilities do |t|
      t.string :name, null: false
      # nil resource_type = a global ability that applies to any resource.
      t.string :resource_type
      t.string :description

      t.timestamps
    end

    add_index :dyn_auth_abilities, [ :name, :resource_type ], unique: true,
      name: "index_dyn_auth_abilities_on_name_and_resource_type"
  end
end
