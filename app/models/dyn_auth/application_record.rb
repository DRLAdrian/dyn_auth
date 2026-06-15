module DynAuth
  # Abstract base for the engine's models. Keeps DynAuth tables/connections
  # separable from the host's ApplicationRecord.
  class ApplicationRecord < ActiveRecord::Base
    self.abstract_class = true
  end
end
