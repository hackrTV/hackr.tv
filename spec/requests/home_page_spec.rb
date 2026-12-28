require "rails_helper"

# Server-rendered home page (Hotwire migration Phase 3); the idle state is
# the console (2026-10-28): banner + status block + one-line rows + prompt.
RSpec.describe "Home page", type: :request do
  describe "GET /" do
    it "renders the console when nothing is scheduled or live" do
      get "/"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include('class="console"')
      expect(response.body).to include('data-controller="terminal"')
      expect(response.body).to include('data-boot="pending"')
      expect(response.body).to include('id="greetings"') # the banner, drawn by the console
      expect(response.body).not_to include("chrome-ascii") # not by the chrome
      expect(response.body).to include("HACKR.TV BROADCAST SYSTEM")
      expect(response.body).to include("● ONLINE")
      expect(response.body).to include("ANONYMOUS")
      expect(response.body).to include("UNSCHEDULED")
      expect(response.body).to include("NO RECORD")
      expect(response.body).to include("// FEATURED ARTISTS //")
      expect(response.body).to include('data-command="0"')
      expect(response.body).to include("// PLATFORM SERVICES //")
      expect(response.body).to include('data-command="fm"')
      expect(response.body).to include('data-command="schedule"')
      expect(response.body).not_to include('data-command="uplink"') # logged-in only, like the nav
      expect(response.body).to include("// TRANSMISSION READY. SELECT YOUR DESTINATION. //")
      expect(response.body).to include('class="console-input"')
      expect(response.body).not_to include("live-embed")
    end

    it "fills the status block from the last and next broadcasts" do
      artist = create(:artist, name: "The.CyberPul.se")
      create(:hackr_stream, artist: artist, title: "NODE SESSIONS 07",
        started_at: Time.zone.local(2026, 10, 21, 20, 0), ended_at: Time.zone.local(2026, 10, 21, 22, 0))
      next_at = 3.days.from_now.change(hour: 20, min: 0)
      create(:hackr_stream, artist: artist, title: "NODE SESSIONS 08", started_at: nil, scheduled_at: next_at)

      get "/"

      expect(response.body).to include("LAST TX")
      expect(response.body).to include("2126-10-21 20:00") # century-shifted, compact
      expect(response.body).to include('href="/schedule">NODE SESSIONS 07</a>') # no recording → the schedule
      expect(response.body).not_to include("· VOD")
      expect(response.body).to include("NEXT TX")
      expect(response.body).to include((next_at + 100.years).strftime("%Y-%m-%d %H:%M"))
      expect(response.body).to include("NODE SESSIONS 08")
      expect(response.body).not_to include("UNSCHEDULED")
      expect(response.body).not_to include("NO RECORD")
    end

    it "links LAST TX to the recording on the VIDZ archive when one is attached — XERAEN's too" do
      create(:artist, :thecyberpulse)
      xeraen = create(:artist, :xeraen)
      recorded = create(:hackr_stream, :with_vod, artist: xeraen, title: "Chaddin Session")

      get "/"

      expect(response.body).to include("href=\"/thecyberpulse/vidz/#{recorded.id}\">Chaddin Session</a>")
      expect(response.body).to include("· VOD")
    end

    it "keeps LAST TX on the schedule when the recording has no page (an artist outside the archive)" do
      recorded = create(:hackr_stream, :with_vod, title: "Guest Set")

      get "/"

      expect(response.body).to include('href="/schedule">Guest Set</a>')
      expect(response.body).not_to include("/vidz/#{recorded.id}")
      expect(response.body).not_to include("· VOD")
    end

    it "keeps LAST TX on the schedule while VIDZ is closed" do
      create(:artist, :thecyberpulse)
      recorded = create(:hackr_stream, :with_vod, artist: create(:artist, :xeraen), title: "Chaddin Session")
      SitePart.set!(:vidz, false)

      get "/"

      expect(response.body).to include('href="/schedule">Chaddin Session</a>')
      expect(response.body).not_to include("/vidz/#{recorded.id}")
      expect(response.body).not_to include("· VOD")
    end

    it "lists a console row only while its part is open" do
      get "/"

      expect(response.body).not_to include('data-command="wire"', 'data-command="grid"')
      expect(response.body).to include("(fm vault codex logs schedule)", "an artist index")

      SitePart.set!(:wire, true)
      SitePart.set!(:music, false)
      SitePart.set!(:codex, false)
      get "/"

      expect(response.body).to include('data-command="wire"', "(wire logs schedule)")
      expect(response.body).not_to include('data-command="fm"', 'data-command="vault"', 'data-command="codex"')
    end

    it "lists an artist only while its own part is open, and closes the indices up" do
      get "/"
      expect(response.body).to include('data-command="0" href="/thecyberpulse"', 'data-command="1" href="/wavelength-zero"',
        'data-command="2" href="/voiceprint"', "(0 1 2)")

      SitePart.set!(:music, false)
      get "/"
      expect(response.body).to include("// FEATURED ARTISTS //", 'data-command="0" href="/thecyberpulse"', "(0)")
      expect(response.body).not_to include('href="/wavelength-zero"', 'href="/voiceprint"', 'data-command="1"')

      SitePart.set!(:music, true)
      SitePart.set!(:thecyberpulse, false)
      get "/"
      expect(response.body).to include('data-command="0" href="/wavelength-zero"', 'data-command="1" href="/voiceprint"', "(0 1)")
      expect(response.body).not_to include('href="/thecyberpulse"', 'data-command="2"')

      SitePart.set!(:music, false)
      get "/"
      expect(response.body).not_to include("// FEATURED ARTISTS //", 'data-command="0"', "an artist index")
    end

    it "draws no empty section when every listed part is closed" do
      SitePart::PARTS.each_key { |key| SitePart.set!(key, false) }

      get "/"

      expect(response.body).to include('class="console"', "? help")
      expect(response.body).not_to include("// PLATFORM SERVICES //", "// FEATURED ARTISTS //", "type a tag", "SELECT YOUR DESTINATION")
    end

    it "lists every row for an admin, whatever is closed" do
      SitePart::PARTS.each_key { |key| SitePart.set!(key, false) }
      admin = create(:grid_hackr, :admin, password: "hackthegrid")
      post "/grid/login", params: {hackr_alias: admin.hackr_alias, password: "hackthegrid"}

      get "/"

      expect(response.body).to include("(fm vault grid wire uplink codex logs schedule)", "// FEATURED ARTISTS //")
    end

    it "renders the live embed with the docked uplink chat when live (Phase 5)" do
      artist = create(:artist)
      create(:hackr_stream, artist: artist, title: "FRACTURE SESSIONS",
        is_live: true, live_url: "https://www.youtube.com/watch?v=abc123xyz00")
      live_channel = create(:chat_channel, :livestream_only, slug: "live", name: "#live")
      create(:chat_message, chat_channel: live_channel, grid_hackr: create(:grid_hackr), content: "Docked chat packet")

      get "/"

      expect(response.body).to include("live-embed")
      expect(response.body).to include("FRACTURE SESSIONS")
      expect(response.body).to include("https://www.youtube.com/embed/abc123xyz00")
      expect(response.body).to include("[=] THEATER")
      expect(response.body).to include('class="theater-exit"') # floating exit shown in theater mode
      expect(response.body).to include('data-controller="theater stream-watch uplink-dock"')
      expect(response.body).to include("live-side-panel--uplink")
      expect(response.body).to include("Docked chat packet")
      expect(response.body).to include("to transmit packets") # anonymous login prompt
      expect(response.body).not_to include("OPEN UPLINK") # interim link panel replaced
      expect(response.body).to include("chrome-ascii") # the chrome's centered banner stays for the embed
      expect(response.body).not_to include('class="console"')
    end

    it "falls back to the link panel when no livestream channel exists" do
      artist = create(:artist)
      create(:hackr_stream, artist: artist, title: "FRACTURE SESSIONS",
        is_live: true, live_url: "https://www.youtube.com/watch?v=abc123xyz00")

      get "/"

      expect(response.body).to include("OPEN UPLINK")
      expect(response.body).not_to include("live-side-panel--uplink")
    end

    it "renders the live video without a side panel while Uplink is closed" do
      create(:hackr_stream, artist: create(:artist), title: "FRACTURE SESSIONS",
        is_live: true, live_url: "https://www.youtube.com/watch?v=abc123xyz00")
      live_channel = create(:chat_channel, :livestream_only, slug: "live", name: "#live")
      create(:chat_message, chat_channel: live_channel, grid_hackr: create(:grid_hackr), content: "Docked chat packet")
      SitePart.set!(:uplink, false)

      get "/"

      expect(response.body).to include("https://www.youtube.com/embed/abc123xyz00", "[=] THEATER")
      expect(response.body).not_to include("live-side-panel", "Docked chat packet", "OPEN UPLINK", "turbo-cable-stream-source")
    end

    it "renders the scheduled banner and starting-soon hero" do
      artist = create(:artist)
      create(:hackr_stream, artist: artist, title: "COMING TRANSMISSION",
        scheduled_at: 30.minutes.ago) # within the 1-hour starting_soon window

      get "/"

      expect(response.body).to include("STREAM STARTING SOON")
      expect(response.body).to include("COMING TRANSMISSION")
      expect(response.body).to include("chrome-ascii")
      expect(response.body).not_to include('class="console"')
    end

    it "renders the countdown banner for a future stream" do
      artist = create(:artist)
      create(:hackr_stream, artist: artist, title: "FUTURE SIGNAL", scheduled_at: 3.days.from_now)

      get "/"

      expect(response.body).to include("NEXT STREAM:")
      expect(response.body).to include("FUTURE SIGNAL")
      expect(response.body).to include('data-controller="countdown"')
      expect(response.body).to include('class="console"') # idle content below the banner
    end
  end
end
