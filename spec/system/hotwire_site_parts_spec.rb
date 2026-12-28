require "rails_helper"

RSpec.describe "Hotwire site parts", type: :system do
  let(:artist) { create(:artist, name: "Wave Artist") }

  it "lands an operative on home and browses without a player bar while music, the artists and the grid are closed" do
    hackr = create(:grid_hackr, password: "hackthegrid")
    %i[music thecyberpulse xeraen].each { |key| SitePart.set!(key, false) }
    errors = []
    page.driver.browser.on("Runtime.exceptionThrown") { |params| errors << params.dig("exceptionDetails", "text") }
    page.driver.browser.on("Runtime.consoleAPICalled") { |params| errors << params["args"].to_s if params["type"] == "error" }

    visit "/grid/login"
    fill_in "hackr_alias", with: hackr.hackr_alias
    fill_in "password", with: "hackthegrid"
    click_button "CONNECT"

    expect(page).to have_current_path("/")
    expect(page).to have_css(".console-row a[data-command='codex']")
    expect(page).to have_no_css(".console-section--artists")
    expect(page).to have_no_css("#player-bar", visible: :all)
    page.execute_script("window.__turbo_marker = true")

    find(".tui-nav .header-nav-item a[href='/codex']").click

    expect(page).to have_current_path("/codex")
    expect(page).to have_css(".tui-nav .header-nav-item", text: /\A4 Codex/)
    expect(page).to have_no_css("#player-bar", visible: :all)
    expect(page.evaluate_script("window.__turbo_marker")).to eq(true)
    expect(errors).to be_empty
  end

  it "plays an open artist's track in the bar, without playlists, while music is closed" do
    hackr = create(:grid_hackr, password: "hackthegrid")
    xeraen = create(:artist, :xeraen)
    ep = create(:release, :ep, artist: xeraen, name: "XORDIUM", slug: "xordium")
    create(:track, :with_audio, artist: xeraen, release: ep, title: "Only Tone")
    create(:track, artist: xeraen, release: ep, title: "Silent Stub", track_number: 2)
    SitePart.set!(:music, false)
    SitePart.set!(:thecyberpulse, false)

    visit "/grid/login"
    fill_in "hackr_alias", with: hackr.hackr_alias
    fill_in "password", with: "hackthegrid"
    click_button "CONNECT"
    expect(page).to have_current_path("/")
    expect(page).to have_css("#player-bar", visible: :all)

    visit "/xeraen/releases/xordium"
    find(".track-row", text: "Only Tone").find(".play-track-btn").click

    expect(page).to have_button("❚❚ PAUSE", id: "play-pause-btn", wait: 10)
    expect(page).to have_css("#player-bar #track-title", text: "Only Tone")
    expect(page).to have_no_css(".player-add-to-playlist", visible: :all)
    expect(page).to have_no_css("meta[name='playlists-open']", visible: :all)
    expect(page).to have_no_css("a[href^='/vault']", visible: :all)

    find(".track-row", text: "Only Tone").right_click
    expect(page).to have_css(".track-context-menu__item", count: 3)
    expect(page).to have_no_css(".track-context-menu__header")
  end

  it "drops a playing player bar, and stops it, on the first visit after music and the artists close" do
    create(:track, :with_audio, artist: artist, release: create(:release, artist: artist), title: "Only Tone")

    visit "/vault"
    find(".track-row", text: "Only Tone").click
    expect(page).to have_button("❚❚ PAUSE", id: "play-pause-btn", wait: 10)
    page.execute_script("window.__audio = document.querySelector('#player-bar audio')")

    %i[music thecyberpulse xeraen].each { |key| SitePart.set!(key, false) }
    page.execute_script("window.Turbo.visit('/codex')")

    expect(page).to have_current_path("/codex")
    expect(page).to have_css(".tui-nav")
    expect(page).to have_no_css("#player-bar", visible: :all)
    expect(page).to have_no_css(".tui-nav a[href='/vault']", visible: :all)
    sleep 0.5 # past the player's 100ms auto-resume of an unexpected pause
    expect(page.evaluate_script("window.__audio.paused")).to eq(true)
    expect(page.evaluate_script("getComputedStyle(document.documentElement).getPropertyValue('--player-bar-h').trim()")).to be_in(["", "0px"])
  end
end
