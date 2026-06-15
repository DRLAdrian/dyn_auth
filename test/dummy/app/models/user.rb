# Principal (role holder). `dyn_auth_principal` wires up Rolify's `rolify` and
# the DynAuth::Principal runtime check API (`user.allowed?(:update, post)`).
class User < ApplicationRecord
  dyn_auth_principal

  has_many :posts, foreign_key: :author_id, inverse_of: :author, dependent: :nullify
end
