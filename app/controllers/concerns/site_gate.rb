# A route names its part with `defaults: {site_part: …}` in
# config/routes.rb; a route without one is always on.
module SiteGate
  extend ActiveSupport::Concern

  included do
    helper_method :site_part_open?, :site_path_open?
  end

  private

  def require_site_part
    key = request.path_parameters[:site_part]&.to_sym
    return if key.nil? || site_part_states.fetch(key)

    if admin_hackr?
      @admin_preview = true
      return
    end

    respond_to do |format|
      format.html do
        @preview_title = SitePart::PARTS.dig(key, :title)
        render "shared/coming_soon", layout: "application", status: (request.get? || request.head?) ? :ok : :forbidden
      end
      format.json do
        render json: {success: false, error: "This feature has not opened to the public yet."}, status: :forbidden
      end
      format.any { head :forbidden }
    end
  end

  def site_part_open?(key)
    admin_hackr? || site_part_states.fetch(key)
  end

  def site_path_open?(path)
    key = Rails.application.routes.recognize_path(path.split("?").first)[:site_part]
    key.nil? || site_part_open?(key.to_sym)
  end

  def artist_part_open?(artist)
    site_part_open?(:music) || site_part_open?(SitePart.for_artist(artist.slug))
  end

  def site_part_states
    @site_part_states ||= SitePart.states
  end
end
