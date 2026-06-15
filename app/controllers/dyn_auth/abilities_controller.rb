module DynAuth
  # The ability catalog. Read-only listing plus runtime registration/removal so
  # an operator can wire a new operation into dynamic auth without a reseed.
  class AbilitiesController < ApplicationController
    def index
      @abilities = Ability.order(:resource_type, :name)
    end

    def new
      @ability = Ability.new
    end

    def create
      @ability = Ability.new(ability_params)
      # Blank resource type means a global ability.
      @ability.resource_type = nil if @ability.resource_type.blank?

      if @ability.save
        redirect_to abilities_path, notice: "Ability '#{@ability.name}' registered."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def destroy
      ability = Ability.find(params[:id])
      ability.destroy
      redirect_to abilities_path, notice: "Ability '#{ability.name}' removed."
    end

    private

    def ability_params
      params.require(:ability).permit(:name, :resource_type, :description)
    end

    # Resource types discovered from the dyn_auth_resource macro (plus Rolify's
    # resourcified types and any explicit config override). Offered as
    # suggestions in the new-ability form, not as a hard constraint — an
    # operator can still type any resource type.
    helper_method :dyn_auth_resource_type_options
    def dyn_auth_resource_type_options
      DynAuth.resource_models
    end
  end
end
