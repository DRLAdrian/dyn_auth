require_relative "lib/dyn_auth/version"

Gem::Specification.new do |spec|
  spec.name        = "dyn_auth"
  spec.version     = DynAuth::VERSION
  spec.authors     = [ "VLAD" ]
  spec.email       = [ "drladrianv@gmail.com" ]
  spec.homepage    = "https://github.com/vlad/dyn_auth"
  spec.summary     = "Dynamic role-based authorization for Rails, on top of Rolify and Pundit."
  spec.description = "DynAuth wraps Rolify (role assignment + resource scoping) and Pundit " \
                     "(policy checks) and adds a dynamic layer where permissions are toggled " \
                     "at runtime through an admin UI. Designed with clean extension points so " \
                     "group-based and relationship-based scoping can be added later as plugins."
  spec.license     = "MIT"

  # Prevent pushing this gem to RubyGems.org. To allow pushes either set the "allowed_push_host"
  # to allow pushing to a single host or delete this section to allow pushing to any host.
  spec.metadata["allowed_push_host"] = "https://rubygems.org"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,db,lib}/**/*", "MIT-LICENSE", "Rakefile", "README.md"]
  end

  spec.add_dependency "rails", ">= 8.1.3"
  spec.add_dependency "rolify", ">= 6.0"
  spec.add_dependency "pundit", ">= 2.3"
end
