require "rails_helper"

RSpec.describe "Site gate", type: :request do
  let(:zone) { create(:grid_zone) }
  let(:room) { create(:grid_room, grid_zone: zone) }
  let!(:admin) do
    create(:grid_hackr, :admin, password: "hackthegrid", current_room: room,
      stats: {"tutorial_completed" => true})
  end
  let!(:hackr) { create(:grid_hackr, password: "hackthegrid") }
  let!(:tcp) { create(:artist, slug: "thecyberpulse", name: "The.CyberPul.se") }

  def log_in!(as)
    post "/grid/login", params: {hackr_alias: as.hackr_alias, password: "hackthegrid"}
  end

  def turbo_stream_headers
    {"Accept" => "text/vnd.turbo-stream.html"}
  end

  def set_all!(enabled)
    SitePart::PARTS.each_key { |key| SitePart.set!(key, enabled) }
  end

  pages = {
    music: "/fm", thecyberpulse: "/thecyberpulse", xeraen: "/xeraen", vidz: "/thecyberpulse/vidz",
    schedule: "/schedule", codex: "/codex", handbook: "/handbook", logs: "/logs", code: "/code",
    timeline: "/timeline", wire: "/wire", uplink: "/uplink", grid: "/grid", tactical: "/grid/1337",
    feed: "/feed", terminal: "/terminal"
  }

  it "has a page for every part" do
    expect(pages.keys).to eq(SitePart::PARTS.keys)
  end

  pages.each do |key, path|
    describe "#{key} (#{path})" do
      it "is the coming-soon page for anonymous visitors and operatives while closed" do
        set_all!(true)
        SitePart.set!(key, false)

        get path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include(%(<h1 class="grid-coming-soon-title">#{ERB::Util.html_escape(SitePart::PARTS[key][:title])}</h1>))
        expect(response.body).to include("will open soon", 'class="tui-nav nav-desktop"')
        expect(response.body).not_to include("ADMIN PREVIEW")

        log_in!(hackr)
        get path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("will open soon")
      end

      it "is the page under the ADMIN PREVIEW banner for admins while closed" do
        set_all!(true)
        SitePart.set!(key, false)
        log_in!(admin)

        get path
        expect(response).to have_http_status(:ok)
        expect(response.body).not_to include("will open soon")
        # /terminal renders in its own bare layout, which has no notices slot.
        expect(response.body).to include("ADMIN PREVIEW", "admins only") unless key == :terminal
      end

      it "is the page without the banner while open" do
        set_all!(true)
        log_in!(admin)

        get path
        expect(response).to have_http_status(:ok)
        expect(response.body).not_to include("ADMIN PREVIEW")
        expect(response.body).not_to include("will open soon")
      end
    end
  end

  describe "JSON" do
    {music: "/api/tracks", wire: "/api/pulses", feed: "/api/world_events"}.each do |key, path|
      it "403s #{path} while #{key} is closed and serves it while open" do
        SitePart.set!(key, false)
        get path
        expect(response).to have_http_status(:forbidden)
        expect(response.parsed_body).to eq("success" => false, "error" => "This feature has not opened to the public yet.")

        SitePart.set!(key, true)
        get path
        expect(response).to have_http_status(:ok)
      end
    end

    it "403s a closed part before asking anyone to log in" do
      post "/api/grid/command", params: {input: "look"}
      expect(response).to have_http_status(:forbidden)
      expect(response.parsed_body["error"]).to match(/not opened/)

      post "/api/pulses", params: {pulse: {content: "hello"}}
      expect(response).to have_http_status(:forbidden)

      SitePart.set!(:grid, true)
      post "/api/grid/command", params: {input: "look"}
      expect(response).to have_http_status(:unauthorized)
    end

    it "403s granted non-admins on the command API while the grid is closed" do
      create(:feature_grant, grid_hackr: hackr, feature: FeatureGrant::PULSE_GRID)
      log_in!(hackr)
      post "/api/grid/command", params: {input: "look"}

      expect(response).to have_http_status(:forbidden)
      expect(response.parsed_body["error"]).to match(/not opened/)
    end

    it "403s the WIRE's profile and pin APIs to an operative while the WIRE is closed" do
      log_in!(hackr)

      get "/api/profiles/#{hackr.hackr_alias.downcase}"
      expect(response).to have_http_status(:forbidden)

      patch "/api/profile/pins", params: {pulse_ids: []}, as: :json
      expect(response).to have_http_status(:forbidden)

      SitePart.set!(:wire, true)
      get "/api/profiles/#{hackr.hackr_alias.downcase}"
      expect(response).to have_http_status(:ok)
    end

    it "serves admins a closed part" do
      log_in!(admin)

      get "/api/pulses"
      expect(response).to have_http_status(:ok)

      get "/api/profiles/#{admin.hackr_alias.downcase}"
      expect(response).to have_http_status(:ok)
    end
  end

  describe "requests that are not a page view" do
    it "answers a form post to a closed part with the coming-soon page and 403" do
      log_in!(hackr)
      post "/wire/pulses", params: {content: "hello"}

      expect(response).to have_http_status(:forbidden)
      expect(response.body).to include("will open soon")
      expect(Pulse.count).to eq(0)
    end

    it "answers a frame request to a closed part with the whole coming-soon page" do
      SitePart.set!(:uplink, false)
      get "/uplink/members", headers: {"Turbo-Frame" => "uplink-members-frame"}

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("will open soon", 'class="tui-nav nav-desktop"')
      expect(response.body).to include('<meta name="turbo-visit-control" content="reload">')

      get "/uplink"
      expect(response.body).not_to include("turbo-visit-control")
    end

    it "answers a turbo-stream request to a closed part with a bare 403" do
      create(:feature_grant, grid_hackr: hackr, feature: FeatureGrant::PULSE_GRID)
      log_in!(hackr)

      post "/wire/pulses", params: {content: "hello"}, headers: turbo_stream_headers
      expect(response).to have_http_status(:forbidden)
      expect(response.body).to be_empty

      post "/grid/commands", params: {input: "look"}, headers: turbo_stream_headers
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "the WIRE" do
    it "gates profile and single-pulse pages" do
      pulse = create(:pulse, grid_hackr: admin)
      log_in!(hackr)

      get "/wire/#{admin.hackr_alias.downcase}"
      expect(response.body).to include("will open soon")

      get "/wire/pulse/#{pulse.id}"
      expect(response.body).to include("will open soon")
    end

    it "opens on the next request after the flip" do
      get "/wire"
      expect(response.body).to include("will open soon")

      SitePart.set!(:wire, true)
      get "/wire"
      expect(response.body).not_to include("will open soon")
      expect(response.body).to include("wire-feed")

      SitePart.set!(:wire, false)
      get "/wire"
      expect(response.body).to include("will open soon")
    end
  end

  describe "the grid" do
    it "shows the coming-soon page to non-admins even with the feature grant" do
      create(:feature_grant, grid_hackr: hackr, feature: FeatureGrant::PULSE_GRID)
      log_in!(hackr)

      get "/grid"
      expect(response.body).to include("will open soon")

      get "/achievements"
      expect(response.body).to include("will open soon")
    end

    it "closes every meta page and the tactical frames with it" do
      log_in!(hackr)

      %w[/missions /schematics /loadout /deck /transit /grid/1337/tabs/status /grid/1337/map].each do |path|
        get path
        expect(response.body).to include("will open soon"), path
      end
    end

    it "sends anonymous visitors to login once it is open" do
      SitePart.set!(:grid, true)

      get "/grid"
      expect(response).to redirect_to(%r{/grid/login})
    end

    it "keeps the grant gate behind the switch" do
      SitePart.set!(:grid, true)
      hackr.update!(stats: {"tutorial_completed" => true}) # a first login starts the tutorial, which grants pulse_grid
      log_in!(hackr)

      get "/grid"
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("THE PULSE GRID", "will open soon")
      expect(response.body).not_to include("grid-terminal")
    end

    it "closes tactical with the grid, whatever tactical's own switch says" do
      create(:feature_grant, grid_hackr: hackr, feature: FeatureGrant::TACTICAL_GRID)
      hackr.update!(current_room: room, stats: {"tutorial_completed" => true})
      SitePart.set!(:tactical, true)
      log_in!(hackr)

      get "/grid/1337"
      expect(response.body).to include("TACTICAL GRID", "will open soon")

      SitePart.set!(:grid, true)
      get "/grid/1337"
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("will open soon")
    end
  end

  describe "music, the artists and vidz" do
    let!(:xeraen) { create(:artist, slug: "xeraen", name: "XERAEN") }
    let!(:recording) { create(:hackr_stream, :livestream_with_vod, artist: tcp, title: "Broadcast One") }
    let(:release) { create(:release, artist: xeraen, name: "Omniwave One") }
    let!(:track) { create(:track, artist: xeraen, release: release, title: "First Signal") }
    let!(:sibling) { create(:track, artist: xeraen, release: release, title: "Second Signal", track_number: 2) }

    it "serves each artist's landing, bio and catalog while music is closed" do
      SitePart.set!(:music, false)

      ["/thecyberpulse", "/thecyberpulse/bio", "/thecyberpulse/releases", "/xeraen", "/xeraen/bio",
        "/xeraen/releases", "/xeraen/releases/#{release.slug}", "/xeraen/trackz/#{track.slug}"].each do |path|
        get path
        expect(response).to have_http_status(:ok), path
        expect(response.body).not_to include("will open soon"), path
      end

      ["/fm", "/vault", "/f/net", "/wavelength-zero", "/wavelength-zero/releases"].each do |path|
        get path
        expect(response.body).to include(%(<h1 class="grid-coming-soon-title">hackr.fm</h1>)), path
      end
    end

    it "closes one artist without the other, and without music" do
      SitePart.set!(:xeraen, false)

      ["/xeraen", "/xeraen/bio", "/xeraen/releases", "/xeraen/releases/#{release.slug}",
        "/xeraen/trackz/#{track.slug}"].each do |path|
        get path
        expect(response.body).to include(%(<h1 class="grid-coming-soon-title">XERAEN</h1>)), path
      end

      ["/thecyberpulse", "/thecyberpulse/releases", "/fm", "/vault"].each do |path|
        get path
        expect(response).to have_http_status(:ok), path
        expect(response.body).not_to include("will open soon"), path
      end

      SitePart.set!(:xeraen, true)
      SitePart.set!(:thecyberpulse, false)
      get "/thecyberpulse/bio"
      expect(response.body).to include(%(<h1 class="grid-coming-soon-title">The.CyberPul.se</h1>))
      get "/xeraen"
      expect(response.body).not_to include("will open soon")
    end

    it "serves the recordings while music and the artists are closed" do
      SitePart.set!(:music, false)
      SitePart.set!(:thecyberpulse, false)
      SitePart.set!(:xeraen, false)

      get "/thecyberpulse/vidz"
      expect(response.body).to include("Broadcast One")
      expect(response.body).not_to include("will open soon")

      get "/thecyberpulse/vidz/#{recording.id}"
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("will open soon")

      post "/api/artists/thecyberpulse/vods/#{recording.id}/watch"
      expect(response).to have_http_status(:no_content)

      get "/fm"
      expect(response.body).to include("will open soon")
      get "/thecyberpulse"
      expect(response.body).to include("will open soon")
      get "/thecyberpulse/releases"
      expect(response.body).to include("will open soon")

      get "/xeraen/vidz"
      expect(response).to redirect_to("/thecyberpulse/vidz")
    end

    it "serves music and the artists while the recordings are closed" do
      SitePart.set!(:vidz, false)

      get "/thecyberpulse"
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("will open soon")

      get "/thecyberpulse/vidz"
      expect(response.body).to include(%(<h1 class="grid-coming-soon-title">VIDZ</h1>))
      get "/thecyberpulse/vidz/#{recording.id}"
      expect(response.body).to include("will open soon")

      post "/api/artists/thecyberpulse/vods/#{recording.id}/watch"
      expect(response).to have_http_status(:forbidden)

      get "/xeraen/vidz/#{recording.id}"
      expect(response).to redirect_to("/thecyberpulse/vidz/#{recording.id}")
    end

    it "redirects the legacy /trackz paths with every part closed" do
      set_all!(false)

      get "/trackz"
      expect(response).to redirect_to("/thecyberpulse/releases")
      get "/trackz/#{track.slug}"
      expect(response).to redirect_to("/xeraen/trackz/#{track.slug}")

      follow_redirect!
      expect(response.body).to include(%(<h1 class="grid-coming-soon-title">XERAEN</h1>))
    end

    it "keeps /sector/x on music" do
      SitePart.set!(:music, false)
      get "/sector/x"
      expect(response.body).to include(%(<h1 class="grid-coming-soon-title">hackr.fm</h1>))

      SitePart.set!(:music, true)
      SitePart.set!(:thecyberpulse, false)
      SitePart.set!(:xeraen, false)
      get "/sector/x"
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("will open soon")
    end

    describe "play and bio credit" do
      let(:other) { create(:artist, slug: "system-rot", name: "System Rot") }
      let!(:other_track) { create(:track, artist: other, release: create(:release, artist: other)) }

      it "records for an open artist while music is closed" do
        SitePart.set!(:music, false)
        log_in!(hackr)

        expect { post "/api/tracks/#{track.id}/play_credit" }.to change(GridHackrTrackPlay, :count).by(1)
        expect(response).to have_http_status(:no_content)
        expect { post "/api/artists/xeraen/bio_viewed" }.to change(HackrPageView, :count).by(1)
        expect(response).to have_http_status(:no_content)
      end

      it "refuses with 403 and records nothing while the artist and music are both closed" do
        SitePart.set!(:music, false)
        SitePart.set!(:xeraen, false)
        log_in!(hackr)

        expect { post "/api/tracks/#{track.id}/play_credit" }.not_to change(GridHackrTrackPlay, :count)
        expect(response).to have_http_status(:forbidden)
        expect { post "/api/artists/xeraen/bio_viewed" }.not_to change(HackrPageView, :count)
        expect(response).to have_http_status(:forbidden)
      end

      it "records while music is open, whatever the artist's own switch says" do
        SitePart.set!(:xeraen, false)
        log_in!(hackr)

        expect { post "/api/tracks/#{track.id}/play_credit" }.to change(GridHackrTrackPlay, :count).by(1)
        expect(response).to have_http_status(:no_content)
        expect { post "/api/artists/xeraen/bio_viewed" }.to change(HackrPageView, :count).by(1)
        expect(response).to have_http_status(:no_content)
      end

      it "refuses another artist's track and bio while music is closed" do
        SitePart.set!(:music, false)
        log_in!(hackr)

        expect { post "/api/tracks/#{other_track.id}/play_credit" }.not_to change(GridHackrTrackPlay, :count)
        expect(response).to have_http_status(:forbidden)
        expect { post "/api/artists/system-rot/bio_viewed" }.not_to change(HackrPageView, :count)
        expect(response).to have_http_status(:forbidden)
      end

      it "answers an anonymous call 204 and records nothing, open or closed" do
        set_all!(false)

        expect { post "/api/tracks/#{track.id}/play_credit" }.not_to change(GridHackrTrackPlay, :count)
        expect(response).to have_http_status(:no_content)
        expect { post "/api/artists/xeraen/bio_viewed" }.not_to change(HackrPageView, :count)
        expect(response).to have_http_status(:no_content)
      end

      it "records for an admin with everything closed" do
        set_all!(false)
        log_in!(admin)

        expect { post "/api/tracks/#{other_track.id}/play_credit" }.to change(GridHackrTrackPlay, :count).by(1)
        expect(response).to have_http_status(:no_content)
        expect { post "/api/artists/xeraen/bio_viewed" }.to change(HackrPageView, :count).by(1)
        expect(response).to have_http_status(:no_content)
      end

      it "keeps the other artist and track JSON on music" do
        SitePart.set!(:music, false)

        ["/api/tracks", "/api/tracks/#{track.id}", "/api/artists", "/api/artists/xeraen", "/api/artists/xeraen/tracks"].each do |path|
          get path
          expect(response).to have_http_status(:forbidden), path
        end
      end
    end
  end

  describe "the nav" do
    it "lists /feed for admins only while the feed is closed, and for everyone once it opens" do
      log_in!(hackr)
      get "/"
      expect(response.body).not_to include('href="/feed"')

      SitePart.set!(:feed, true)
      get "/"
      expect(response.body).to include('href="/feed"')

      SitePart.set!(:feed, false)
      reset!
      log_in!(admin)
      get "/"
      expect(response.body).to include('href="/feed"')
    end
  end

  describe "what no switch reaches" do
    before { set_all!(false) }

    it "keeps home, login, the overlay data and the admin surfaces answering" do
      get "/"
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("will open soon")

      get "/grid/login"
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("will open soon")

      get "/api/overlay/now-playing"
      expect(response).to have_http_status(:ok)

      token_admin, token = create_admin_with_token
      get "/api/admin/capabilities", headers: admin_headers_for(token_admin, token)
      expect(response).to have_http_status(:ok)

      log_in!(admin)
      get "/root"
      expect(response).to have_http_status(:ok)
    end

    it "sends a logged-out admin from /root to the login page, not the closed grid" do
      get "/root"
      expect(response).to redirect_to("/grid/login")
    end

    it "ignores a site_part in the query string" do
      get "/?site_part=wire"
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("will open soon")

      get "/grid/login?site_part=grid"
      expect(response.body).not_to include("will open soon")
    end
  end
end
