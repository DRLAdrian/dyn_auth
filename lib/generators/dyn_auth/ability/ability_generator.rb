require "rails/generators/base"

module DynAuth
  module Generators
    # `rails g dyn_auth:ability NAME [--resource Post] [--description "..."] [--policy]`
    #
    # Wires a new operation into dynamic authorization. It appends a
    # `config.register_ability` line to the initializer (idempotent) so the
    # ability is version-controlled and reproducible via seeds. With --policy it
    # also adds a matching query method to the resource's policy. A freshly added
    # controller action becomes toggleable after this generator + db:seed.
    class AbilityGenerator < Rails::Generators::Base
      INITIALIZER = "config/initializers/dyn_auth.rb".freeze
      MARKER = "# === dyn_auth:ability generator inserts below ===".freeze

      argument :name, type: :string, desc: "Operation name, e.g. publish"
      class_option :resource, type: :string, default: nil,
        desc: "Resource type the ability applies to (omit for a global ability)"
      class_option :description, type: :string, default: nil
      class_option :policy, type: :boolean, default: false,
        desc: "Also add a query method to the resource's policy"

      def register_ability
        unless File.exist?(File.join(destination_root, INITIALIZER))
          say_status :skip, "#{INITIALIZER} not found — run `rails g dyn_auth:install` first", :red
          return
        end

        if File.read(File.join(destination_root, INITIALIZER)).include?(registration_line.strip)
          say_status :identical, "ability already registered", :blue
          return
        end

        inject_into_file INITIALIZER, "  #{registration_line}", after: "#{MARKER}\n"
      end

      def add_policy_method
        return unless options[:policy] && options[:resource]

        policy_path = "app/policies/#{options[:resource].underscore}_policy.rb"
        unless File.exist?(File.join(destination_root, policy_path))
          say_status :skip, "#{policy_path} not found — add `def #{name}? = allowed?(:#{name}, record)` yourself", :yellow
          return
        end

        inject_into_class policy_path, "#{options[:resource]}Policy" do
          "  def #{name}?\n    user.allowed?(:#{name}, record)\n  end\n"
        end
      end

      def print_next_steps
        say "\nRegistered ability '#{name}'#{resource_suffix}. Apply it with:", :green
        say "  bin/rails dyn_auth:seed_abilities\n"
        say "Then toggle it per role in the admin UI. The controller action only needs `authorize @record`."
      end

      private

      def registration_line
        parts = [ "\"#{name}\"" ]
        parts << "resource: \"#{options[:resource]}\"" if options[:resource]
        parts << "description: \"#{options[:description]}\"" if options[:description]
        "config.register_ability #{parts.join(', ')}\n"
      end

      def resource_suffix
        options[:resource] ? " on #{options[:resource]}" : " (global)"
      end
    end
  end
end
