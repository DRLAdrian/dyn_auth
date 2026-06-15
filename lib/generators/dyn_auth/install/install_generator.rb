require "rails/generators/base"

module DynAuth
  module Generators
    # `rails g dyn_auth:install [PrincipalModel]`
    #
    # One-command bootstrap for a host app:
    #   * copies the configuration initializer,
    #   * runs Rolify's generator to create the Role model + roles tables,
    #   * installs the DynAuth migrations,
    #   * wires DynAuth.seed_abilities! into db/seeds.rb,
    #   * prints the remaining manual steps.
    class InstallGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)

      argument :principal, type: :string, default: "User",
        desc: "The model that holds roles (default: User)"

      def copy_initializer
        copy_file "initializer.rb", "config/initializers/dyn_auth.rb"
      end

      # Delegates role storage to Rolify rather than duplicating it.
      def install_rolify
        generate "rolify", "Role", principal
      end

      # Engines expose `<engine>:install:migrations` automatically.
      def install_migrations
        rake "dyn_auth:install:migrations"
      end

      def wire_seeds
        seeds = "db/seeds.rb"
        create_file seeds, "" unless File.exist?(File.join(destination_root, seeds))
        line = "DynAuth.seed_abilities!\n"
        append_to_file(seeds, "\n# Sync the DynAuth ability catalog into the database.\n#{line}") \
          unless File.read(File.join(destination_root, seeds)).include?("DynAuth.seed_abilities!")
      end

      def print_next_steps
        say "\nDynAuth installed. Next steps:", :green
        say <<~STEPS
          1. Add `dyn_auth_principal` to #{principal} and `dyn_auth_resource` to your resource models.
          2. Edit config/initializers/dyn_auth.rb (or use `rails g dyn_auth:resource Post`).
          3. Run: bin/rails db:migrate && bin/rails db:seed
          4. Mount the admin UI in config/routes.rb:
               mount DynAuth::Engine => "/dyn_auth"
             …and secure it via `config.admin_authorizer` in the initializer.
          5. Subclass DynAuth::BasePolicy for each resource (e.g. PostPolicy).
        STEPS
      end
    end
  end
end
