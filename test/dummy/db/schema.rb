# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_06_15_000005) do
  create_table "dyn_auth_abilities", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "description"
    t.string "name", null: false
    t.string "resource_type"
    t.datetime "updated_at", null: false
    t.index ["name", "resource_type"], name: "index_dyn_auth_abilities_on_name_and_resource_type", unique: true
  end

  create_table "dyn_auth_permissions", force: :cascade do |t|
    t.integer "ability_id", null: false
    t.datetime "created_at", null: false
    t.boolean "enabled", default: false, null: false
    t.bigint "role_id", null: false
    t.datetime "updated_at", null: false
    t.index ["ability_id"], name: "index_dyn_auth_permissions_on_ability_id"
    t.index ["role_id", "ability_id"], name: "index_dyn_auth_permissions_on_role_and_ability", unique: true
    t.index ["role_id"], name: "index_dyn_auth_permissions_on_role_id"
  end

  create_table "posts", force: :cascade do |t|
    t.integer "author_id"
    t.datetime "created_at", null: false
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["author_id"], name: "index_posts_on_author_id"
  end

  create_table "roles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.integer "resource_id"
    t.string "resource_type"
    t.datetime "updated_at", null: false
    t.index ["name", "resource_type", "resource_id"], name: "index_roles_on_name_and_resource_type_and_resource_id"
    t.index ["resource_type", "resource_id"], name: "index_roles_on_resource"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email"
    t.datetime "updated_at", null: false
  end

  create_table "users_roles", id: false, force: :cascade do |t|
    t.integer "role_id"
    t.integer "user_id"
    t.index ["role_id"], name: "index_users_roles_on_role_id"
    t.index ["user_id", "role_id"], name: "index_users_roles_on_user_id_and_role_id"
    t.index ["user_id"], name: "index_users_roles_on_user_id"
  end

  add_foreign_key "dyn_auth_permissions", "dyn_auth_abilities", column: "ability_id"
  add_foreign_key "posts", "users", column: "author_id"
end
