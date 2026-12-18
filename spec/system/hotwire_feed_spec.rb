require "rails_helper"

# Phase 3: world feed terminal — typed initial render + live appends via
# the Publisher's dual-publish.
RSpec.describe "Hotwire world feed", type: :system do
  before { SitePart.set!(:feed, true) }

  it "types the initial events" do
    WorldEvent.create!(event_type: "hackr_registered", hackr_alias: "GhostWire", data: {})

    visit "/feed"

    expect(page).to have_content("HACKR.TV // WORLD FEED")
    # typed-line runs at 16ms/char — wait for the full line
    expect(page).to have_content("GhostWire connected to THE PULSE GRID for the first time", wait: 10)
    expect(page).to have_content("1 events loaded")
  end

  it "appends and types live events over the stream" do
    visit "/feed"
    expect(page).to have_content("Awaiting signal...")
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all, wait: 10)
    page.execute_script("window.__turbo_marker = true")

    WorldEventFeed::Publisher.publish(
      event_type: "clearance_up", hackr_alias: "NullSec", data: {new_clearance: 7}
    )

    expect(page).to have_content("NullSec reached CLEARANCE 7", wait: 10)
    expect(page.evaluate_script("window.__turbo_marker")).to eq(true)
  end

  it "shows non-admins the coming-soon page while the feed is closed" do
    SitePart.set!(:feed, false)

    visit "/feed"

    expect(page).to have_content("will open soon")
    expect(page).to have_no_content("HACKR.TV // WORLD FEED")
  end
end
