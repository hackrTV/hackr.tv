require "rails_helper"

RSpec.describe NavigationHelper, type: :helper do
  # Phase 7 decommission: the HOTWIRE_PATHS registry is gone. nav_link_to
  # must never emit data-turbo=false — a full page load kills the
  # permanent audio player, so every nav link stays Turbo-navigable.
  describe "#nav_link_to" do
    it "renders a plain Turbo-navigable link" do
      html = helper.nav_link_to("/vault") { "VAULT" }
      expect(html).to include('href="/vault"')
      expect(html).to include("VAULT")
      expect(html).not_to include("data-turbo")
    end

    it "passes the css class through" do
      html = helper.nav_link_to("/wire", css_class: "nav-item") { "WIRE" }
      expect(html).to include('class="nav-item"')
      expect(html).not_to include("data-turbo")
    end
  end

  describe "#band_namespace_active?" do
    it "is true on band namespaces, including nested catalog paths" do
      allow(helper.request).to receive(:path).and_return("/system-rot")
      expect(helper.band_namespace_active?).to be(true)

      allow(helper.request).to receive(:path).and_return("/blitzbeam/releases/7")
      expect(helper.band_namespace_active?).to be(true)
    end

    it "is false on the headliner namespaces and elsewhere" do
      allow(helper.request).to receive(:path).and_return("/thecyberpulse/bio")
      expect(helper.band_namespace_active?).to be(false)

      allow(helper.request).to receive(:path).and_return("/xeraen")
      expect(helper.band_namespace_active?).to be(false)

      allow(helper.request).to receive(:path).and_return("/wire")
      expect(helper.band_namespace_active?).to be(false)
    end
  end

  describe "#nav_number" do
    let(:numbers) { NavigationHelper::NAV_ORDER.index_with { |item| helper.nav_number(item) }.compact }

    # The helper reads three controller helper methods a helper spec's view lacks.
    def view_as(logged_in: false, admin: false)
      helper.define_singleton_method(:logged_in?) { logged_in }
      helper.define_singleton_method(:admin_hackr?) { admin }
      helper.define_singleton_method(:site_part_open?) { |key| admin || SitePart.enabled?(key) }
    end

    context "with every part open" do
      before { SitePart::PARTS.each_key { |key| SitePart.set!(key, true) } }

      it "numbers a logged-out visitor's nav as the literals did" do
        view_as

        expect(numbers).to eq(home: 0, cyberpulse: 1, xeraen: 2, fm: 3, fnet: 4, wire: 5, timeline: 6, codex: 7, logs: 8, grid: 9)
      end

      it "numbers a logged-in operative's nav as the literals did" do
        view_as(logged_in: true)

        expect(numbers).to eq(home: 0, cyberpulse: 1, xeraen: 2, fm: 3, fnet: 4, wire: 5, uplink: 6, timeline: 7, codex: 8, handbook: 9, logs: 10, grid: 11)
      end
    end

    it "numbers /root last for an admin, whatever is closed" do
      view_as(logged_in: true, admin: true)

      expect(numbers).to include(wire: 5, grid: 11, root: 12)
    end

    it "closes the gaps a closed part leaves" do
      SitePart.set!(:music, false)
      SitePart.set!(:codex, false)
      view_as

      expect(numbers).to eq(home: 0, cyberpulse: 1, timeline: 2, logs: 3, grid: 4)
    end

    it "drops The.CyberPul.se only when music and VIDZ are both closed" do
      SitePart.set!(:music, false)
      SitePart.set!(:vidz, false)
      view_as

      expect(helper.nav_number(:cyberpulse)).to be_nil
    end
  end

  describe "#nav_active?" do
    it "matches root exactly and other paths by prefix" do
      allow(helper.request).to receive(:path).and_return("/")
      expect(helper.nav_active?("/")).to be(true)
      expect(helper.nav_active?("/vault")).to be(false)

      allow(helper.request).to receive(:path).and_return("/fm/radio")
      expect(helper.nav_active?("/fm")).to be(true)
      expect(helper.nav_active?("/")).to be(false)
    end
  end
end
