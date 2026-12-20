require "rails_helper"

RSpec.describe "Hotwire site parts", type: :system do
  let(:artist) { create(:artist, name: "Wave Artist") }

  it "lands an operative on home and browses without a player bar while music and the grid are closed" do
    hackr = create(:grid_hackr, password: "hackthegrid")
    SitePart.set!(:music, false)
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

  it "drops a playing player bar, and stops it, on the first visit after music closes" do
    create(:track, :with_audio, artist: artist, release: create(:release, artist: artist), title: "Only Tone")

    visit "/vault"
    find(".track-row", text: "Only Tone").click
    expect(page).to have_button("❚❚ PAUSE", id: "play-pause-btn", wait: 10)
    page.execute_script("window.__audio = document.querySelector('#player-bar audio')")

    SitePart.set!(:music, false)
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
