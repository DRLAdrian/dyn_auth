module DynAuth
  # Lists Rolify roles and renders the per-role ability toggle matrix.
  class RolesController < ApplicationController
    def index
      @roles = Role.order(:resource_type, :name)
    end

    def show
      @role = Role.find(params[:id])
      @abilities = Ability.order(:resource_type, :name)
      # ability_id => enabled?, so the view can render checkbox state in one pass
      @enabled = Permission.where(role: @role).pluck(:ability_id, :enabled).to_h
    end
  end
end
