require "rails_helper"

# The nav is written twice (desktop dropdowns, mobile overlay); every
# example checks both halves.
RSpec.describe "Nav gating", type: :request do
  let!(:admin) { create(:grid_hackr, :admin, password: "hackthegrid") }
  let!(:hackr) { create(:grid_hackr, password: "hackthegrid") }

  let(:grid_pages) { %w[/grid /achievements /missions /schematics /loadout /deck].map { |path| link(path) } }

  def log_in!(as)
    post "/grid/login", params: {hackr_alias: as.hackr_alias, password: "hackthegrid"}
  end

  def halves
    get "/"
    [
      response.body[/<nav class="tui-nav nav-desktop">.*?<\/nav>/m],
      response.body[/<div class="nav-mobile".*?<div class="top-notices">/m]
    ]
  end

  def numbers(half)
    half.scan(/-text">(\d+)<\/span>|section-title">(\d+)\./).flatten.compact.map(&:to_i)
  end

  def link(path) = %(href="#{path}")

  it "hides the WIRE and the grid pages from anonymous visitors and operatives in the default state" do
    halves.each do |half|
      expect(half).not_to include(link("/wire"), *grid_pages)
      expect(half).to include(link("/fm"), link("/codex"), link("/grid/login"), link("/grid/register"))
      expect(numbers(half)).to eq((0..8).to_a)
    end

    log_in!(hackr)
    halves.each do |half|
      expect(half).not_to include(link("/wire"), link("/root"), *grid_pages)
      expect(half).to include(link("/uplink"), link("/handbook"), link("/grid/identity"))
      expect(numbers(half)).to eq((0..10).to_a)
    end
  end

  it "drops Uplink and Handbook for an operative once they close" do
    log_in!(hackr)
    get "/"
    expect(response.body).to include('data-command="uplink"')

    SitePart.set!(:uplink, false)
    SitePart.set!(:handbook, false)

    halves.each do |half|
      expect(half).not_to include(link("/uplink"), link("/handbook"))
      expect(numbers(half)).to eq((0..8).to_a)
    end
    expect(response.body).not_to include('data-command="uplink"')
  end

  it "shows an admin every entry, /root numbered last" do
    SitePart::PARTS.each_key { |key| SitePart.set!(key, false) }
    log_in!(admin)

    halves.each do |half|
      expect(half).to include(link("/wire"), link("/feed"), link("/schedule"), link("/thecyberpulse/vidz"),
        link("/fm/playlists"), link("/code"), link("/grid/1337"), *grid_pages)
      expect(numbers(half)).to eq((0..12).to_a)
      expect(half).to match(/red-255-text">12<\/span> \/root/)
    end
  end

  it "adds the WIRE once it opens" do
    SitePart.set!(:wire, true)

    halves.each do |half|
      expect(half).to include(link("/wire"))
      expect(numbers(half)).to eq((0..9).to_a)
    end
  end

  it "lists the grid pages for an operative once the grid opens, /grid/1337 only with tactical and the grant" do
    SitePart.set!(:grid, true)
    log_in!(hackr)

    halves.each do |half|
      expect(half).to include(*grid_pages)
      expect(half).not_to include(link("/grid/1337"))
    end

    SitePart.set!(:tactical, true)
    halves.each { |half| expect(half).not_to include(link("/grid/1337")) }

    create(:feature_grant, grid_hackr: hackr, feature: "tactical_grid")
    halves.each { |half| expect(half).to include(link("/grid/1337")) }

    SitePart.set!(:tactical, false)
    halves.each { |half| expect(half).not_to include(link("/grid/1337")) }
  end

  it "keeps /code and /fm/playlists on their own parts, not the grid's" do
    log_in!(hackr)
    halves.each { |half| expect(half).to include(link("/code"), link("/fm/playlists")) }

    SitePart.set!(:grid, true)
    SitePart.set!(:code, false)
    SitePart.set!(:music, false)
    halves.each { |half| expect(half).not_to include(link("/code"), link("/fm/playlists")) }
  end

  it "shares The.CyberPul.se between its own part and VIDZ" do
    SitePart.set!(:thecyberpulse, false)
    halves.each do |half|
      expect(half).to include(link("/thecyberpulse/vidz"), link("/xeraen"), link("/fm"))
      expect(half).to match(/1(<\/span>&nbsp;The\.CyberPul\.se|\. THE\.CYBERPUL\.SE)/)
      expect(half).not_to include(link("/thecyberpulse"), link("/thecyberpulse/bio"), link("/thecyberpulse/releases"))
      expect(numbers(half)).to eq((0..8).to_a)
    end

    SitePart.set!(:thecyberpulse, true)
    SitePart.set!(:vidz, false)
    halves.each do |half|
      expect(half).to include(link("/thecyberpulse"), link("/thecyberpulse/bio"), link("/thecyberpulse/releases"))
      expect(half).not_to include(link("/thecyberpulse/vidz"))
      expect(numbers(half)).to eq((0..8).to_a)
    end

    SitePart.set!(:thecyberpulse, false)
    halves.each do |half|
      expect(half).not_to match(/cyberpul\.se/i)
      expect(numbers(half)).to eq((0..7).to_a)
    end
  end

  it "keeps both artists in the nav while music is closed, and XERAEN on its own switch" do
    SitePart.set!(:music, false)
    halves.each do |half|
      expect(half).to include(link("/thecyberpulse"), link("/thecyberpulse/bio"), link("/thecyberpulse/releases"),
        link("/thecyberpulse/vidz"), link("/xeraen"), link("/xeraen/bio"), link("/xeraen/releases"))
      expect(half).to match(/2(<\/span>&nbsp;XERAEN\.net|\. XERAEN\.NET)/)
      expect(half).not_to include(link("/fm"), link("/vault"), link("/f/net"))
      expect(numbers(half)).to eq((0..6).to_a)
    end

    SitePart.set!(:music, true)
    SitePart.set!(:xeraen, false)
    halves.each do |half|
      expect(half).not_to match(/xeraen/i)
      expect(half).to include(link("/thecyberpulse"), link("/fm"))
      expect(numbers(half)).to eq((0..7).to_a)
    end
  end

  it "drops /schedule, the terminal button and a section left empty with their parts" do
    desktop, mobile = halves
    expect(desktop).to include(link("/schedule"), "data-terminal-open")
    expect(mobile).to include(link("/schedule"), "MORE")

    %i[schedule terminal timeline codex logs].each { |key| SitePart.set!(key, false) }

    desktop, mobile = halves
    expect(desktop).not_to include(link("/schedule"), "data-terminal-open")
    expect(mobile).not_to include(link("/schedule"), "MORE")
    expect(numbers(desktop)).to eq(numbers(mobile)).and eq((0..5).to_a)
  end

  it "leaves the player bar and the terminal egg out of the layout with their parts, except for an admin" do
    get "/codex"
    expect(response.body).to include('id="player-bar"', 'data-controller="terminal-egg"')
    tracked = response.body.scan(/<[^>]*data-turbo-track="reload"[^>]*>/)

    %i[music thecyberpulse xeraen terminal].each { |key| SitePart.set!(key, false) }
    get "/codex"
    expect(response.body).not_to include('id="player-bar"', "audio-element", 'data-controller="terminal-egg"')
    expect(response.body.scan(/<[^>]*data-turbo-track="reload"[^>]*>/)).to eq(tracked)

    log_in!(admin)
    get "/codex"
    expect(response.body).to include('id="player-bar"', 'data-controller="terminal-egg"')
  end

  it "keeps the player bar while one artist is open, without playlists until music opens" do
    log_in!(hackr)
    get "/codex"
    expect(response.body).to include('id="player-bar"', "+ Playlist", '<meta name="playlists-open"')
    tracked = response.body.scan(/<[^>]*data-turbo-track="reload"[^>]*>/)

    SitePart.set!(:music, false)
    SitePart.set!(:thecyberpulse, false)
    get "/codex"
    expect(response.body).to include('id="player-bar"', "audio-element")
    expect(response.body).not_to include("+ Playlist", "playlists-open")
    expect(response.body.scan(/<[^>]*data-turbo-track="reload"[^>]*>/)).to eq(tracked)

    reset!
    get "/codex"
    expect(response.body).to include('id="player-bar"')
    expect(response.body).not_to include("+ Playlist", "playlists-open")

    SitePart.set!(:music, true)
    get "/codex"
    expect(response.body).not_to include("+ Playlist", "playlists-open")
  end
end
