module NavigationHelper
  # Nav link helper. The migration-era hotwire_path? gate (data-turbo=false
  # for SPA paths) is gone — every path is Turbo-navigable now.
  def nav_link_to(path, css_class: nil, &block)
    options = {}
    options[:class] = css_class if css_class
    link_to(path, **options, &block)
  end

  # Mirrors the SPA's isActive: exact match for "/", prefix match elsewhere.
  def nav_active?(path)
    return request.path == "/" if path == "/"
    request.path == path || request.path.start_with?("#{path}/")
  end

  # Every artist slug except the two with their own nav entries. On these
  # namespaces the hackr.fm item lights up.
  BAND_NAV_SLUGS = (ArtistCatalogHelper::ARTIST_THEME_SLUGS - %w[thecyberpulse xeraen]).freeze

  def band_namespace_active?
    BAND_NAV_SLUGS.any? { |slug| nav_active?("/#{slug}") }
  end

  NAV_ORDER = %i[home cyberpulse xeraen fm fnet wire uplink timeline codex handbook logs grid root].freeze

  # The number of a top-level nav entry, nil when this viewer does not get
  # the entry: closed parts leave the nav and the numbers close up.
  def nav_number(item)
    @nav_items ||= NAV_ORDER.select do |entry|
      case entry
      when :home, :grid then true
      when :cyberpulse then site_part_open?(:music) || site_part_open?(:vidz)
      when :xeraen, :fm, :fnet then site_part_open?(:music)
      when :uplink, :handbook then logged_in? && site_part_open?(entry)
      when :root then admin_hackr?
      else site_part_open?(entry)
      end
    end
    @nav_items.index(item)
  end

  def prerelease_mode
    APP_SETTINGS[:prerelease_mode]
  end

  def prerelease_banner_text
    APP_SETTINGS[:prerelease_banner_text]
  end
end
