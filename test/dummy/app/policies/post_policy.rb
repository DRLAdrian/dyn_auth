# Host policy: dynamic authorization with zero rules. Standard CRUD queries and
# custom actions (e.g. publish?) all resolve through the permission table.
class PostPolicy < DynAuth::BasePolicy
end
