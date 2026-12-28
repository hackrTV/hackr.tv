Rails.application.routes.draw do
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", :as => :rails_health_check

  # Root route — Hotwire (migrated Phase 3)
  root "home#show"

  # XERAEN vidz redirect to thecyberpulse
  get "xeraen/vidz", to: redirect("/thecyberpulse/vidz")
  get "xeraen/vidz/:id", to: redirect("/thecyberpulse/vidz/%{id}")

  # Artist routes — Hotwire (migrated Phase 4).
  # thecyberpulse + xeraen keep bespoke landing/bio pages (vidz lives on
  # thecyberpulse; the xeraen redirects above cover the old paths) and
  # wavelength-zero its custom profile; the other slugs render band
  # profiles (eleven configured in BandProfile::CONFIG, the rest fall
  # back to the Coming Soon screen). The catalog
  # (releases/trackz) is shared by all slugs. Unrouted /bio and /vidz on
  # generic slugs 404 like the SPA's client-side router did.
  artist_slugs = %w[thecyberpulse xeraen system-rot wavelength-zero voiceprint
    temporal-blue-drift injection-vector cipher-protocol blitzbeam
    apex-overdrive ethereality neon-hearts offline heartbreak-havoc
    the-pulse-grid]

  %w[thecyberpulse xeraen].each do |artist_slug|
    scope artist_slug, defaults: {artist_slug: artist_slug, site_part: artist_slug} do
      get "/", to: "artist_pages##{artist_slug}_landing"
      get "bio", to: "artist_pages##{artist_slug}_bio"
    end
  end
  scope "thecyberpulse", defaults: {artist_slug: "thecyberpulse", site_part: "vidz"} do
    get "vidz", to: "artist_catalog#vidz"
    get "vidz/:id", to: "artist_catalog#vidz_show"
  end

  get "wavelength-zero", to: "artist_pages#wavelength_zero", defaults: {artist_slug: "wavelength-zero", site_part: "music"}

  (artist_slugs - %w[thecyberpulse xeraen wavelength-zero]).each do |artist_slug|
    get artist_slug, to: "band_profiles#show", defaults: {artist_slug: artist_slug, site_part: "music"}
  end

  artist_slugs.each do |artist_slug|
    scope artist_slug, defaults: {artist_slug: artist_slug, site_part: SitePart.for_artist(artist_slug).to_s} do
      get "releases", to: "artist_catalog#releases"
      get "releases/:id", to: "artist_catalog#release"
      get "trackz/:id", to: "artist_catalog#track"
    end
  end

  # Sector X — Hotwire (migrated Phase 4)
  get "sector/x", to: "artist_pages#sector_x", as: :sector_x, defaults: {site_part: "music"}

  # Legacy routes for backward compatibility (redirects to new paths)
  get "trackz", to: "tracks#legacy_redirect", as: :legacy_tracks
  get "trackz/:id", to: "tracks#legacy_redirect_show", as: :legacy_track

  # THE PULSE GRID routes. Terminal (/grid, Phase 6a), tactical
  # (/grid/1337, Phase 6b–6d), and auth + account pages (Phase 2) are all
  # server-rendered. Route
  # names for verify/reset/confirm are load-bearing — GridMailer builds
  # email links with them.
  scope "grid" do
    get "/", to: "grid/game#show", as: :grid, defaults: {site_part: "grid"}
    post "commands", to: "grid/commands#create", as: :grid_commands, defaults: {site_part: "grid"}
    # Tactical surface — Hotwire (migrated Phase 6b–6d).
    get "1337", to: "grid/tactical#show", as: :grid_tactical, defaults: {site_part: "tactical"}
    get "1337/tabs/:tab", to: "grid/tactical_tabs#show", as: :grid_tactical_tab, defaults: {site_part: "tactical"}
    get "1337/panels/:panel", to: "grid/tactical_panels#show", as: :grid_tactical_panel, defaults: {site_part: "tactical"}
    get "1337/map", to: "grid/tactical_map#show", as: :grid_tactical_map, defaults: {site_part: "tactical"}

    scope module: :grid do
      get "login", to: "sessions#new", as: :grid_login
      post "login", to: "sessions#create"
      get "login/verify", to: "sessions#totp", as: :grid_login_verify
      post "login/verify", to: "sessions#verify_totp"

      get "register", to: "registrations#new", as: :grid_register
      post "register", to: "registrations#create"
      get "verify/:token", to: "registrations#verify", as: :grid_verify
      post "verify/:token", to: "registrations#complete", as: :grid_complete_registration

      get "forgot_password", to: "passwords#forgot", as: :grid_forgot_password
      post "forgot_password", to: "passwords#request_reset"
      get "reset_password/:token", to: "passwords#edit", as: :grid_password_reset
      post "reset_password/:token", to: "passwords#update", as: :grid_update_password

      get "confirm_email_change/:token", to: "email_changes#show", as: :grid_confirm_email_change
      post "confirm_email_change/:token", to: "email_changes#confirm", as: :grid_do_confirm_email_change

      get "identity", to: "identities#show", as: :grid_identity
      patch "identity", to: "identities#update"
      post "identity/email_change", to: "email_changes#create", as: :grid_request_email_change
      post "identity/password_reset", to: "passwords#request_for_current", as: :grid_request_password_reset

      get "identity/two-factor", to: "two_factor#show", as: :grid_two_factor
      get "identity/two-factor/setup", to: "two_factor#setup", as: :grid_two_factor_setup
      post "identity/two-factor/enable", to: "two_factor#enable", as: :grid_two_factor_enable
      delete "identity/two-factor", to: "two_factor#destroy"
      post "identity/two-factor/backup_codes", to: "two_factor#backup_codes", as: :grid_two_factor_backup_codes
    end
  end

  # Vault (promoted from /fm/pulse-vault) — Hotwire (migrated Phase 4)
  get "vault", to: "vault#show", as: :vault, defaults: {site_part: "music"}
  get "fm/pulse-vault", to: redirect("/vault")
  get "pulse-vault", to: redirect("/vault")

  # hackr.fm routes — Hotwire (migrated Phase 4)
  scope "fm", defaults: {site_part: "music"} do
    get "/", to: "fm#show", as: :fm
    get "releases", to: "fm#releases", as: :fm_releases
    get "radio", to: "radio#show", as: :fm_radio
    get "playlists", to: "playlists#index", as: :fm_playlists
    post "playlists", to: "playlists#create"
    get "playlists/:id", to: "playlists#show", as: :fm_playlist
    patch "playlists/:id", to: "playlists#update"
    delete "playlists/:id", to: "playlists#destroy"
    delete "playlists/:id/tracks/:playlist_track_id", to: "playlists#remove_track", as: :fm_playlist_remove_track
  end

  # Fracture Network roster — Hotwire (migrated Phase 4)
  scope "f", defaults: {site_part: "music"} do
    get "net", to: "bands#index", as: :f_net
  end
  get "fnet", to: redirect("/f/net")

  # Shared playlist - public — Hotwire (migrated Phase 4)
  get "shared/:token", to: "shared_playlists#show", as: :shared_playlist, defaults: {site_part: "music"}

  # HackrLogs (blog) routes — Hotwire (migrated Phase 1)
  scope "logs", defaults: {site_part: "logs"} do
    get "/", to: "logs#index", as: :hackr_logs
    get ":id", to: "logs#show", as: :hackr_log
  end

  # Code browser routes — Hotwire (migrated Phase 1)
  scope "code", defaults: {site_part: "code"} do
    get "/", to: "code#index", as: :code
    get ":repo", to: "code#show", as: :code_repo
    get ":repo/tree/*path", to: "code#tree", as: :code_tree, format: false
    get ":repo/blob/*path", to: "code#blob", as: :code_blob, format: false
  end

  # Timeline route — Hotwire (migrated Phase 1)
  get "timeline", to: "timeline#show", as: :timeline, defaults: {site_part: "timeline"}

  # Grid meta pages — Hotwire (migrated Phase 6e). Read-only browsers;
  # mutations stay terminal commands.
  get "achievements", to: "grid/meta#achievements", as: :achievements, defaults: {site_part: "grid"}
  get "missions", to: "grid/meta#missions", as: :missions, defaults: {site_part: "grid"}
  get "schematics", to: "grid/meta#schematics", as: :schematics, defaults: {site_part: "grid"}
  get "loadout", to: "grid/meta#loadout", as: :loadout, defaults: {site_part: "grid"}
  get "gear", to: redirect("/loadout")
  get "deck", to: "grid/meta#deck", as: :deck_page, defaults: {site_part: "grid"}
  get "transit", to: "grid/meta#transit", as: :transit_page, defaults: {site_part: "grid"}

  # Stream schedule — Hotwire (migrated Phase 1)
  get "schedule", to: "schedule#show", as: :streams_schedule, defaults: {site_part: "schedule"}

  # World Event Feed — Hotwire (migrated Phase 3)
  get "feed", to: "feed#show", as: :world_feed, defaults: {site_part: "feed"}

  # Codex (wiki) routes — Hotwire (migrated Phase 1)
  scope "codex", defaults: {site_part: "codex"} do
    get "/", to: "codex#index", as: :codex
    get ":slug", to: "codex#show", as: :codex_entry
  end

  # Handbook (practical docs for GridHackr users) — Hotwire (migrated Phase 1)
  scope "handbook", defaults: {site_part: "handbook"} do
    get "/", to: "handbook#index", as: :handbook
    get ":slug", to: "handbook#show", as: :handbook_article
  end

  # Vanity profile URLs: /@alias redirects to the canonical /wire/alias.
  # Rails-only (React Router can't match a partial-segment param); covers
  # external links and address-bar entry, which hit Rails first.
  get "/@:alias", to: redirect("/wire/%{alias}"), constraints: {alias: /[A-Za-z0-9_]+/}

  # PulseWire routes — Hotwire (migrated Phase 3). The pulse/:id page and
  # the pulses/* form endpoints are declared before :username so the
  # profile glob can't swallow them.
  scope "wire", defaults: {site_part: "wire"} do
    get "/", to: "wire#index", as: :wire
    post "pulses", to: "wire/pulses#create", as: :wire_pulses
    delete "pulses/:id", to: "wire/pulses#destroy", as: :wire_destroy_pulse
    post "pulses/:id/echo", to: "wire/echoes#create", as: :wire_pulse_echo
    post "pulses/:id/pin", to: "wire/pins#create", as: :wire_pulse_pin
    delete "pulses/:id/pin", to: "wire/pins#destroy"
    patch "pulses/:id/pin/move", to: "wire/pins#move", as: :wire_pulse_pin_move
    get "pulse/:id", to: "wire#pulse", as: :wire_pulse
    get ":username/bio/edit", to: "wire/bios#edit", as: :wire_bio_edit, constraints: {username: /[A-Za-z0-9_]+/}
    patch ":username/bio", to: "wire/bios#update", as: :wire_bio, constraints: {username: /[A-Za-z0-9_]+/}
    get ":username", to: "wire#profile", as: :wire_user, constraints: {username: /[A-Za-z0-9_]+/}
  end

  # Uplink chat — Hotwire (migrated Phase 5). The log endpoint serves the
  # reconnect-recovery frame reload; packets are the form/moderation flow.
  # External tools (relay + synthia) read via LiveChatChannel and post
  # via /api/admin/uplink/send_packet.
  scope "uplink", defaults: {site_part: "uplink"} do
    get "/", to: "uplink#show", as: :uplink
    get "popout", to: "uplink#popout", as: :uplink_popout
    get "log", to: "uplink#log", as: :uplink_log
    get "profiles/:alias", to: "uplink/profiles#show", as: :uplink_profile, constraints: {alias: /[A-Za-z0-9_]+/}
    post "packets", to: "uplink/packets#create", as: :uplink_packets
    post "reads", to: "uplink/reads#create", as: :uplink_reads
    post "packets/:id/drop", to: "uplink/packets#drop", as: :uplink_packet_drop
    post "packets/:id/restore", to: "uplink/packets#restore", as: :uplink_packet_restore
    # Channel pins (Phase 2 item 6): operator+ pin/unpin from a packet's ◆
    # (POSTs like drop/restore — one button_to each), the header's [◆]
    # loads the channel's pinned packets into the shell's uplink-pins frame.
    post "packets/:id/pin", to: "uplink/packets#pin", as: :uplink_packet_pin
    post "packets/:id/unpin", to: "uplink/packets#unpin", as: :uplink_packet_unpin
    get "pins", to: "uplink/pins#show", as: :uplink_pins
    # Search (Phase 2 item 9): the header's [/] SEARCH flips the operatives
    # pane to a form whose GET lands in the shell's uplink-search frame; a
    # hit is a link to /uplink?channel=&around=<id> (the log opens on it).
    get "search", to: "uplink/search#show", as: :uplink_search
    # Roster reload: the uplink Stimulus controller refetches the shell's
    # uplink-members-frame here after a cable reconnect, as it does the log.
    get "members", to: "uplink/members#show", as: :uplink_members
    # Reactions (Phase 2 item 7): GET is the emote picker (the packet's
    # hover :) loads it into the shell's uplink-reactmenu frame), POST
    # toggles the viewer's reaction with that emote (the picker's buttons
    # and the chips themselves both post here).
    get "packets/:id/reactions", to: "uplink/reactions#menu", as: :uplink_packet_reactions
    post "packets/:id/reactions", to: "uplink/reactions#toggle"
    # Operator menu (Phase 2 item 4): inline squelch / blackout / lift. The
    # target is reached through a packet (its author) or a roster callsign,
    # never a bare hackr id, so the menu is no id-to-alias oracle. Callsign
    # URLs are lowercase: LowercaseRedirect 301s mixed-case paths, POSTs too.
    get "packets/:id/menu", to: "uplink/punishments#menu", as: :uplink_packet_menu
    post "packets/:id/squelch", to: "uplink/punishments#squelch", as: :uplink_packet_squelch
    post "packets/:id/blackout", to: "uplink/punishments#blackout", as: :uplink_packet_blackout
    post "packets/:id/lift", to: "uplink/punishments#lift", as: :uplink_packet_lift
    scope "operatives/:token", constraints: {token: /[0-9a-f]{6}/}, as: :uplink_operative do
      get "menu", to: "uplink/punishments#menu"
      post "squelch", to: "uplink/punishments#squelch"
      post "blackout", to: "uplink/punishments#blackout"
      post "lift", to: "uplink/punishments#lift"
    end
  end

  # Terminal SSH access credentials page
  get "terminal", to: "terminal#index", as: :terminal, defaults: {site_part: "terminal"}

  # API routes (for SPA)
  namespace :api, defaults: {format: :json} do
    resources :artists, only: %i[index show], defaults: {site_part: "music"} do
      resources :tracks, only: [:index]
    end
    resources :tracks, only: %i[index show], defaults: {site_part: "music"}
    resources :artists, only: [] do
      post :bio_viewed, on: :member
    end
    resources :tracks, only: [] do
      post :play_credit, on: :member
    end
    get "radio_stations", to: "radio#index", defaults: {site_part: "music"}
    get "radio_stations/:id/playlists", to: "radio#station_playlists", defaults: {site_part: "music"}
    post "radio_stations/:id/tune_in", to: "radio#tune_in", defaults: {site_part: "music"}
    post "artists/:artist_slug/vods/:id/watch", to: "hackr_streams#watch", defaults: {site_part: "vidz"}

    # Grid API routes. The SPA's per-tab JSON loaders are retired
    # (Phase 7); what stays is the programmatic client surface (login +
    # command, envelope spec-locked), session utilities used by Stimulus
    # and admin pages (current_hackr, disconnect), and the Bearer-token
    # external debit endpoint.
    get "grid/current_hackr", to: "grid#current_hackr_info"
    post "grid/login", to: "grid#login"
    delete "grid/disconnect", to: "grid#disconnect"
    post "grid/command", to: "grid#command", defaults: {site_part: "grid"}
    post "grid/debit", to: "grid#debit"

    # Playlists API routes
    resources :playlists, defaults: {site_part: "music"} do
      post "reorder", on: :member
      resources :tracks, controller: "playlist_tracks", only: %i[create destroy]
    end

    # PulseWire API routes
    resources :pulses, only: %i[index show create destroy], defaults: {site_part: "wire"} do
      post "pulse_drop", on: :member
      post "echo", to: "echoes#create"
      get "echoes", to: "echoes#index"
      post "pin", to: "pulse_pins#create"
      delete "pin", to: "pulse_pins#destroy"
    end

    # Public WIRE profile + pin ordering
    get "profiles/:alias", to: "profiles#show", constraints: {alias: /[^\/]+/}, defaults: {site_part: "wire"}
    patch "profile/pins", to: "pulse_pins#reorder", defaults: {site_part: "wire"}

    # Overlay API — the HUD app's data surface (player writes now-playing)
    post "overlay/now-playing", to: "overlay#set_now_playing"
    get "overlay/now-playing", to: "overlay#now_playing"
    get "overlay/alerts/pending", to: "overlay#alerts_pending"

    # World Event Feed (public)
    get "world_events", to: "world_events#index", defaults: {site_part: "feed"}

    # Error reporting (frontend JS errors)
    post "error_report", to: "error_reports#create"

    # Performance metrics (frontend Web Vitals + component timing)
    post "perf/metrics", to: "perf#create"

    # Analytics events (frontend behavior tracking)
    post "analytics/events", to: "analytics#create_batch"

    # Admin API routes (bearer token auth)
    namespace :admin do
      # Meta
      get "capabilities", to: "meta#capabilities"
      get "rate_limit", to: "meta#rate_limit"
      get "stats", to: "meta#stats"

      # Streams
      get "streams/status", to: "streams#status"
      post "streams/go_live", to: "streams#go_live"
      post "streams/end_stream", to: "streams#end_stream"

      # HackrLogs
      get "hackr_logs", to: "hackr_logs#index"
      post "hackr_logs", to: "hackr_logs#create"
      patch "hackr_logs/:slug", to: "hackr_logs#update"

      # Pulses
      post "pulses", to: "pulses#create"
      post "pulses/:pulse_id/echo", to: "pulses#echo"
      post "pulses/splice", to: "pulses#splice"

      # Uplink
      post "uplink/send_packet", to: "uplink#send_packet"

      # Code sync
      post "code/sync", to: "code#sync"

      # World Event Feed
      post "world_events", to: "world_events#create"
    end
  end

  # Admin routes (accessible at /root)
  # NOTE: Most resources are read-only (managed via YAML files)
  # Edit YAML files in data/ directory and run: rails data:load
  namespace :admin, path: "root" do
    root "dashboard#index"

    # Manual testing guide (docs/testing/*.md rendered in-app) + run tracking
    get "test_guide", to: "test_guide#index", as: :test_guide
    get "test_guide/:slug", to: "test_guide#show", as: :test_guide_article
    post "test_guide/:slug/result", to: "test_guide#record_result", as: :test_guide_result
    resources :test_runs, only: %i[index create show update destroy]

    # Analytics dashboard
    get "analytics", to: "analytics_dashboard#index", as: :analytics_dashboard

    # Error tracking
    resources :error_groups, only: %i[index show] do
      member do
        post :resolve
        post :ignore
        post :reopen
      end
    end

    # Data audit
    resources :data_audit_flags, only: [:index] do
      collection do
        post :scan
      end
      member do
        post :acknowledge
        post :reopen
      end
    end

    # Catalog resources (full CRUD)
    resources :artists do
      member do
        delete :purge_avatar, to: "artists#purge_avatar"
        delete :purge_hero_image, to: "artists#purge_hero_image"
        get :history
      end
    end
    resources :releases do
      member do
        delete :purge_cover, to: "releases#purge_cover"
        get :history
      end
    end
    resources :tracks do
      member do
        delete :purge_audio, to: "tracks#purge_audio"
        get :history
      end
    end

    # Content resources (full CRUD)
    resources :codex_entries do
      member do
        get :history
      end
    end
    resources :hackr_logs do
      member do
        get :history
      end
    end

    # System resources (read-only)
    resources :radio_stations, only: %i[index show]
    resources :zone_playlists, only: %i[index show]

    # World Export (download DB → YAML archive)
    get "grid_world_export", to: "grid_world_export#download", as: :grid_world_export

    # Map Editor (zone-scoped visual editor)
    scope "grid_map_editor", as: :grid_map_editor do
      get ":zone_id", to: "grid_map_editor#show", as: :show
      get ":zone_id/data", to: "grid_map_editor#data", as: :data
      post "rooms", to: "grid_map_editor#create_room", as: :create_room
      patch "rooms/:id", to: "grid_map_editor#update_room", as: :update_room
      delete "rooms/:id", to: "grid_map_editor#destroy_room", as: :destroy_room
      post "exits", to: "grid_map_editor#create_exit", as: :create_exit
      patch "exits/:id", to: "grid_map_editor#update_exit", as: :update_exit
      delete "exits/:id", to: "grid_map_editor#destroy_exit", as: :destroy_exit
      post "mobs", to: "grid_map_editor#create_mob", as: :create_mob
      patch "mobs/:id", to: "grid_map_editor#update_mob", as: :update_mob
      delete "mobs/:id", to: "grid_map_editor#remove_mob", as: :remove_mob
      post "encounters", to: "grid_map_editor#create_encounter", as: :create_encounter
      delete "encounters/:id", to: "grid_map_editor#destroy_encounter", as: :destroy_encounter
      # Region scope
      get "region/:region_id", to: "grid_map_editor#region_show", as: :region_show
      get "region/:region_id/data", to: "grid_map_editor#region_data", as: :region_data
    end

    # World resources (full CRUD)
    resources :grid_regions do
      member do
        get :history
      end
    end
    resources :grid_zones do
      member do
        get :history
      end
    end
    resources :grid_rooms do
      member do
        get :history
      end
    end
    resources :grid_mobs do
      member do
        get :history
        post :add_listing
        delete :remove_listing
        delete :purge_avatar
      end
    end
    resources :grid_exits do
      member do
        get :history
      end
    end

    # Grid management (still functional - runtime operations)
    get "grid", to: "grid#index", as: :grid
    post "grid/broadcast", to: "grid#broadcast", as: :grid_broadcast
    post "grid/hackrs/:hackr_id/reset_totp", to: "grid#reset_totp", as: :grid_reset_totp
    post "grid/hackrs/:hackr_id/disable_login", to: "grid#disable_login", as: :grid_disable_login
    post "grid/hackrs/:hackr_id/enable_login", to: "grid#enable_login", as: :grid_enable_login
    post "grid/hackrs/:hackr_id/toggle_service_account", to: "grid#toggle_service_account", as: :grid_toggle_service_account
    post "grid/grant_feature", to: "grid#grant_feature", as: :grid_grant_feature
    delete "grid/revoke_feature", to: "grid#revoke_feature", as: :grid_revoke_feature

    # Grid economy (read-only admin dashboard)
    get "grid_economy", to: "grid_economy#index", as: :grid_economy

    # CRED transaction log (read-only, filterable)
    resources :grid_transactions, only: [:index]

    # Impound records (read-only index + dev-only force actions)
    resources :grid_impound_records, only: [:index] do
      member do
        post :force_recover
        post :force_forfeit
      end
    end

    # Hackr inspector + dev tools (per-hackr)
    resources :grid_hackrs, only: %i[index show] do
      member do
        get :edit_stats
        patch :update_stats
        get :warp
        post :perform_warp
        get :mining_rig
        post :force_activate_rig
        post :force_deactivate_rig
        post :force_install_component
        post :force_uninstall_component
      end
    end
    # Hackr item management (prod-safe)
    get "grid_hackrs/:hackr_id/items", to: "grid_hackr_items#index", as: :grid_hackr_items
    post "grid_hackrs/:hackr_id/items/grant", to: "grid_hackr_items#grant", as: :grant_grid_hackr_item
    delete "grid_hackrs/:hackr_id/items/:id", to: "grid_hackr_items#remove", as: :remove_grid_hackr_item

    # BREACH sandbox (dev-only)
    resources :grid_breach_sandbox, only: %i[new create show] do
      member do
        post :command
        delete :abort
      end
    end

    # NPC Dialogue Tester (dev-only)
    resource :grid_npc_dialogue_tester, only: %i[new create show], controller: "grid_npc_dialogue_tester" do
      post :command
      delete :finish
    end

    # PAC Escape Tester (dev-only)
    resource :grid_pac_escape_tester, only: %i[new create show], controller: "grid_pac_escape_tester" do
      post :command
      delete :finish
    end

    # Grid achievements (runtime CRUD + manual award)
    resources :grid_achievements do
      member do
        post :award
        get :history
      end
    end

    # Grid factions (full CRUD + rep-link management)
    resources :grid_factions do
      member do
        get :history
      end
      collection do
        post :update_rep_links
      end
    end

    # Grid reputations (read + adjust per-hackr)
    resources :grid_hackr_reputations, only: [:index] do
      collection do
        post :adjust
      end
    end

    # Grid reputation event log (read-only)
    resources :grid_reputation_events, only: [:index]

    # Grid item definitions (item master catalog)
    resources :grid_item_definitions, except: [:show] do
      member do
        get :history
      end
    end

    # Grid shops (runtime CRUD + stock management)
    resources :grid_shop_listings do
      member do
        post :restock
        get :history
      end
    end
    resources :grid_shop_transactions, only: [:index]

    # Grid missions (runtime CRUD)
    resource :grid_mission_wizard, only: %i[new create]
    resources :grid_mission_arcs do
      member do
        get :history
      end
    end
    resources :grid_missions do
      member do
        get :history
      end
    end
    resources :grid_hackr_missions, only: %i[index show]

    # BREACH templates
    resources :grid_breach_templates, except: [:show] do
      member do
        get :history
      end
    end

    # BREACH encounters (placed in rooms)
    resources :grid_breach_encounters, except: [:show] do
      member do
        get :history
        post :make_available
      end
    end

    # Transit system
    resources :grid_transit_types, except: [:show] do
      member do
        get :history
      end
    end
    resources :grid_transit_routes do
      member do
        get :history
        post :add_stop
        delete :remove_stop
      end
    end
    resources :grid_slipstream_routes do
      member do
        get :history
      end
    end
    resources :grid_transit_journeys, only: %i[index show] do
      member do
        post :force_abandon
      end
    end

    # Grid schematics (fabrication recipes)
    resources :grid_schematics, except: [:show] do
      member do
        get :history
      end
    end

    # Starting rooms (tutorial graduation choices)
    resources :grid_starting_rooms, except: [:show] do
      member do
        get :history
      end
    end

    # Hackr Handbook (docs — full CRUD)
    resources :handbook_sections do
      member do
        get :history
      end
    end
    resources :handbook_articles do
      member do
        get :history
      end
    end

    # PulseWire moderation (still functional - runtime operations)
    resources :pulse_wire, only: %i[index destroy] do
      collection do
        get "pulse_drops"
        post "bulk_pulse_drop"
        delete "bulk_destroy"
      end
      member do
        post "pulse_drop"
        post "restore"
      end
    end

    # Hackr streams (still functional - runtime operations)
    resources :hackr_streams do
      member do
        post :go_live
        post :end_stream
        post :cancel
      end
    end

    resources :redirects

    # Site parts — the public site's switches (SitePart, SiteGate)
    resources :site_parts, only: [:index] do
      member do
        post :toggle
        get :history
      end
    end

    # Emotes — admin-managed :slug: images rendered in Uplink + WIRE text
    resources :emotes do
      member do
        delete :purge_image
        get :history
      end
    end

    # Uplink admin routes (moderation is still functional)
    resources :uplink, only: [:index] do
      collection do
        get "packets"
        get "punishments"
        get "moderation_log"
      end
    end
    # Channels: new/create + the sidebar tools on the index (↑/↓ swap a
    # channel with its neighbour inside its category; toggle flips
    # is_active). Slug-keyed; the slug is fixed after create.
    get "uplink/channels/new", to: "uplink#new_channel", as: :new_uplink_channel
    post "uplink/channels", to: "uplink#create_channel", as: :uplink_channels
    get "uplink/channels/:slug/edit", to: "uplink#edit_channel", as: :edit_uplink_channel
    patch "uplink/channels/:slug", to: "uplink#update_channel", as: :uplink_channel
    post "uplink/channels/:slug/move", to: "uplink#move_channel", as: :move_uplink_channel
    post "uplink/channels/:slug/toggle", to: "uplink#toggle_channel", as: :toggle_uplink_channel
    delete "uplink/packets/:id", to: "uplink#destroy_packet", as: :destroy_uplink_packet
    post "uplink/packets/:id/drop", to: "uplink#drop_packet", as: :drop_uplink_packet
    post "uplink/packets/:id/restore", to: "uplink#restore_packet", as: :restore_uplink_packet
    post "uplink/users/:id/squelch", to: "uplink#squelch_user", as: :squelch_uplink_user
    post "uplink/users/:id/blackout", to: "uplink#blackout_user", as: :blackout_uplink_user
    delete "uplink/punishments/:id", to: "uplink#lift_punishment", as: :lift_uplink_punishment

    # Overlay admin — controls the data the HUD app reads (now-playing + alerts)
    get "overlays", to: "overlays#index", as: :overlays
    get "overlays/now-playing/edit", to: "overlays#edit_now_playing", as: :edit_overlay_now_playing
    patch "overlays/now-playing", to: "overlays#update_now_playing", as: :update_overlay_now_playing
    resources :overlay_alerts, path: "overlays/alerts", only: %i[index new create show destroy]

    # World Event Feed admin
    resources :world_event_feed, only: [:index] do
      collection do
        patch :settings, action: :update_settings
        post :publish
      end
    end
  end

  # Development-only error page testing routes
  if Rails.env.development?
    get "test/404", to: proc { |_env| [404, {}, [File.read(Rails.public_path.join("404.html"))]] }
    get "test/500", to: proc { |_env| [500, {}, [File.read(Rails.public_path.join("500.html"))]] }
  end

  # Any other artist in the DB gets the profile + catalog routes the
  # static artist_slugs list declares at the top (a profile without a
  # BandProfile::CONFIG entry is the Coming Soon screen).
  scope ":artist_slug", constraints: ->(req) { Artist.exists?(slug: req.path_parameters[:artist_slug]) }, defaults: {site_part: "music"} do
    get "/", to: "band_profiles#show"
    get "releases", to: "artist_catalog#releases"
    get "releases/:id", to: "artist_catalog#release"
    get "trackz/:id", to: "artist_catalog#track"
  end

  # Catch-all route for 404s (must be last)
  # Uses a controller action so ApplicationController before_actions (redirects) still fire
  # Exclude Active Storage paths from catch-all
  match "*path", to: "pages#not_found",
    via: :all,
    constraints: ->(req) { !req.path.start_with?("/rails/active_storage", "/cable") }
end
