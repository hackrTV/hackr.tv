# == Schema Information
#
# Table name: site_parts
# Database name: primary
#
#  id         :integer          not null, primary key
#  enabled    :boolean          not null
#  slug       :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_site_parts_on_slug  (slug) UNIQUE
#
# A part without a row takes its `default`; a part whose `parent` is
# closed is closed whatever its own switch says.
class SitePart < ApplicationRecord
  has_paper_trail

  PARTS = {
    music: {title: "hackr.fm", desc: "hackr.fm, the vault, FNet, the other artists' pages and the player's JSON", default: true},
    thecyberpulse: {title: "The.CyberPul.se", desc: "The landing, bio and catalog under /thecyberpulse", default: true, artist: true},
    xeraen: {title: "XERAEN", desc: "The landing, bio and catalog under /xeraen", default: true, artist: true},
    vidz: {title: "VIDZ", desc: "Recorded streams under /thecyberpulse/vidz", default: true},
    schedule: {title: "Schedule", desc: "The stream schedule at /schedule", default: true},
    codex: {title: "The Codex", desc: "The wiki at /codex", default: true},
    handbook: {title: "Hackr Handbook", desc: "The handbook at /handbook", default: true},
    logs: {title: "Hackr Logs", desc: "The logs at /logs", default: true},
    code: {title: "Code", desc: "The code browser at /code", default: true},
    timeline: {title: "Timeline", desc: "The interactive timeline at /timeline", default: true},
    wire: {title: "The WIRE", desc: "PulseWire, profiles and their JSON", default: false},
    uplink: {title: "Uplink", desc: "The uplink shell, its popout and the live chat socket", default: true},
    grid: {title: "THE PULSE GRID", desc: "The terminal, the meta pages and the command API", default: false},
    tactical: {title: "TACTICAL GRID", desc: "The tactical surface at /grid/1337", default: false, parent: :grid},
    feed: {title: "World Feed", desc: "The world event feed at /feed and its JSON", default: false},
    terminal: {title: "Terminal", desc: "The SSH credentials page at /terminal", default: true}
  }.freeze

  ARTIST_KEYS = PARTS.select { |_, part| part[:artist] }.keys.freeze

  validates :slug, presence: true, uniqueness: true, inclusion: {in: PARTS.keys.map(&:to_s)}

  def self.for_artist(slug)
    key = slug.to_s.to_sym
    ARTIST_KEYS.include?(key) ? key : :music
  end

  def self.own_states
    rows = pluck(:slug, :enabled).to_h
    PARTS.to_h { |key, part| [key, rows.fetch(key.to_s, part[:default])] }
  end

  def self.states
    own = own_states
    own.to_h { |key, enabled| [key, enabled && own.fetch(PARTS[key][:parent], true)] }
  end

  def self.enabled?(key)
    states.fetch(key.to_sym)
  end

  def self.open_for?(key, hackr)
    enabled?(key) || hackr&.admin? == true
  end

  def self.set!(key, enabled)
    find_or_initialize_by(slug: key.to_s).update!(enabled: enabled)
  end

  def to_param = slug

  def title = PARTS.fetch(slug.to_sym)[:title]
end
