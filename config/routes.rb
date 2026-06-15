DynAuth::Engine.routes.draw do
  root to: "roles#index"

  # Per-role matrix: list roles, drill into one to toggle its abilities.
  resources :roles, only: [ :index, :show ] do
    # Save the enabled/disabled state of every ability for this role.
    patch :permissions, on: :member, to: "permissions#update"
  end

  # The ability catalog. new/create/destroy let an operator register an
  # operation (e.g. a freshly added controller action) at runtime so it becomes
  # toggleable without a reseed or deploy.
  resources :abilities, only: [ :index, :new, :create, :destroy ]
end
