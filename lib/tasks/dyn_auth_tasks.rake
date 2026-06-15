namespace :dyn_auth do
  desc "Upsert the configured ability catalog (DynAuth.config.abilities) into the database"
  task seed_abilities: :environment do
    abilities = DynAuth.seed_abilities!
    puts "DynAuth: seeded #{abilities.size} abilities."
  end
end
