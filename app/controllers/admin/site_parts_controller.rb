class Admin::SitePartsController < Admin::ApplicationController
  include Admin::Versionable

  versionable SitePart, find_by: :slug

  def index
    @own_states = SitePart.own_states
    @states = SitePart.states
    @recorded = SitePart.pluck(:slug)
  end

  # POST /root/site_parts/:id/toggle
  def toggle
    key = params[:id].to_sym
    part = SitePart::PARTS.fetch(key) { raise ActiveRecord::RecordNotFound }
    enabled = ActiveModel::Type::Boolean.new.cast(params.require(:enabled))
    SitePart.set!(key, enabled)
    message = if SitePart.enabled?(key)
      "opened to everyone"
    elsif enabled
      "switched on, but stays admins-only until #{SitePart::PARTS.dig(part[:parent], :title)} opens"
    else
      "closed to everyone but admins"
    end
    set_flash_success("#{part[:title]} #{message}.")
    redirect_to admin_site_parts_path
  end
end
