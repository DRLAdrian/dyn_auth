require "rails/generators/base"

module DynAuth
  module Generators
    # `rails g dyn_auth:resource Post`
    #
    # Wires a whole resource into dynamic authorization in one command:
    #   * adds `dyn_auth_resource` to the model,
    #   * registers the 4 default CRUD abilities (read/create/update/destroy)
    #     for it in the initializer,
    #   * generates a `<Model>Policy < DynAuth::BasePolicy` if absent.
    class ResourceGenerator < Rails::Generators::Base
      INITIALIZER = "config/initializers/dyn_auth.rb".freeze
      MARKER = "# === dyn_auth:ability generator inserts below ===".freeze

      argument :model, type: :string, desc: "Resource model name, e.g. Post"

      def add_macro_to_model
        model_path = "app/models/#{model.underscore}.rb"
        unless File.exist?(File.join(destination_root, model_path))
          say_status :skip, "#{model_path} not found — add `dyn_auth_resource` yourself", :yellow
          return
        end

        return if File.read(File.join(destination_root, model_path)).include?("dyn_auth_resource")

        inject_into_class model_path, model, "  dyn_auth_resource\n"
      end

      def register_crud
        unless File.exist?(File.join(destination_root, INITIALIZER))
          say_status :skip, "#{INITIALIZER} not found — run `rails g dyn_auth:install` first", :red
          return
        end

        line = "config.register_crud resource: \"#{model}\"\n"
        return if File.read(File.join(destination_root, INITIALIZER)).include?(line.strip)

        inject_into_file INITIALIZER, "  #{line}", after: "#{MARKER}\n"
      end

      def generate_policy
        policy_path = "app/policies/#{model.underscore}_policy.rb"
        return if File.exist?(File.join(destination_root, policy_path))

        create_file policy_path, <<~RUBY
          # Dynamic authorization for #{model}. Standard CRUD queries and any
          # custom action resolve through the DynAuth permission table.
          class #{model}Policy < DynAuth::BasePolicy
          end
        RUBY
      end

      def print_next_steps
        say "\nWired #{model} for dynamic authorization. Apply the abilities with:", :green
        say "  bin/rails dyn_auth:seed_abilities\n"
        say "Add custom actions later with: rails g dyn_auth:ability <name> --resource #{model}"
      end
    end
  end
end
