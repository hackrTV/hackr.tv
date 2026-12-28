require "rails_helper"

# The drift guard for SiteGate: a public route names a site part or is
# listed here as always on.
RSpec.describe "Site part routes" do
  always_on = %w[
    /up /
    /xeraen/vidz /xeraen/vidz/:id /trackz /trackz/:id /fm/pulse-vault /pulse-vault /fnet /gear /@:alias
    /grid/login /grid/login/verify /grid/register /grid/verify/:token
    /grid/forgot_password /grid/reset_password/:token /grid/confirm_email_change/:token
    /grid/identity /grid/identity/email_change /grid/identity/password_reset
    /grid/identity/two-factor /grid/identity/two-factor/setup /grid/identity/two-factor/enable
    /grid/identity/two-factor/backup_codes
    /api/grid/current_hackr /api/grid/login /api/grid/disconnect /api/grid/debit
    /api/overlay/now-playing /api/overlay/alerts/pending
    /api/error_report /api/perf/metrics /api/analytics/events
    /*path
  ]

  # No part on the route: the action loads its record and asks
  # artist_part_open? before it records anything.
  record_gated = %w[/api/artists/:id/bio_viewed /api/tracks/:id/play_credit]

  let(:public_routes) do
    Rails.application.routes.routes.reject(&:internal).filter_map do |route|
      path = route.path.spec.to_s.delete_suffix("(.:format)")
      next if path.start_with?("/root", "/api/admin", "/rails/", "/recede_", "/resume_", "/refresh_", "/_system_test")
      [path, route.defaults[:site_part]]
    end
  end

  it "gives every public route a known part, or lists it as always on" do
    unclassified = public_routes.select { |path, part| part.nil? && !(always_on + record_gated).include?(path) }.map(&:first).uniq
    expect(unclassified).to be_empty, "public routes with no site_part and no always-on entry: #{unclassified.join(", ")}"

    parts = public_routes.filter_map(&:last).uniq
    expect(parts - SitePart::PARTS.keys.map(&:to_s)).to be_empty
  end

  it "keeps the always-on list honest" do
    ungated = public_routes.select { |_, part| part.nil? }.map(&:first)
    expect(always_on - ungated).to be_empty
    expect(record_gated - ungated).to be_empty
  end

  it "routes at least one path to every part" do
    expect(public_routes.filter_map(&:last).uniq).to match_array(SitePart::PARTS.keys.map(&:to_s))
  end

  it "routes an artist's landing, bio and catalog to the artist's own part" do
    SitePart::ARTIST_KEYS.map(&:to_s).each do |slug|
      %W[/#{slug} /#{slug}/bio /#{slug}/releases /#{slug}/releases/x /#{slug}/trackz/x].each do |path|
        expect(Rails.application.routes.recognize_path(path)).to include(site_part: slug), path
      end
    end

    %w[/wavelength-zero /wavelength-zero/releases /voiceprint/releases/x /system-rot/trackz/x].each do |path|
      expect(Rails.application.routes.recognize_path(path)).to include(site_part: "music"), path
    end
  end

  it "reads the part into the request's path parameters" do
    expect(Rails.application.routes.recognize_path("/wire")).to include(site_part: "wire")
    expect(Rails.application.routes.recognize_path("/api/pulses/1/echo", method: :post)).to include(site_part: "wire")
    expect(Rails.application.routes.recognize_path("/api/playlists/1/tracks", method: :post)).to include(site_part: "music")
    expect(Rails.application.routes.recognize_path("/thecyberpulse/vidz/9")).to include(site_part: "vidz")
    expect(Rails.application.routes.recognize_path("/grid/login")).not_to include(:site_part)
    expect(Rails.application.routes.recognize_path("/sector/x")).to include(site_part: "music")
    expect(Rails.application.routes.recognize_path("/api/tracks/1")).to include(site_part: "music")
    expect(Rails.application.routes.recognize_path("/api/artists/xeraen/tracks")).to include(site_part: "music")
    expect(Rails.application.routes.recognize_path("/api/tracks/1/play_credit", method: :post)).not_to include(:site_part)
    expect(Rails.application.routes.recognize_path("/api/artists/xeraen/bio_viewed", method: :post)).not_to include(:site_part)
    expect(Rails.application.routes.recognize_path("/trackz/x")).not_to include(:site_part)
  end
end
