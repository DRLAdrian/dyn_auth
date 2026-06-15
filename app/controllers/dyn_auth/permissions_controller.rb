module DynAuth
  # Persists the per-role ability matrix submitted from roles#show. Checked
  # abilities become enabled permissions; everything else is disabled.
  class PermissionsController < ApplicationController
    def update
      role = Role.find(params[:id])
      enabled_ids = Array(params[:enabled_ability_ids]).reject(&:blank?).map(&:to_i)

      Ability.find_each do |ability|
        should_enable = enabled_ids.include?(ability.id)
        permission = Permission.find_or_initialize_by(role: role, ability: ability)
        # Don't persist disabled rows for abilities that were never enabled —
        # absence already means "disabled", so skip the noise.
        next if permission.new_record? && !should_enable

        permission.update!(enabled: should_enable)
      end

      redirect_to role_path(role), notice: "Permissions updated for #{role.name}."
    end
  end
end
