require "rails_helper"

RSpec.describe SitePart do
  let(:hackr) { create(:grid_hackr) }
  let(:admin) { create(:grid_hackr, :admin) }

  describe ".states" do
    it "takes the registry defaults when there are no rows" do
      expect(described_class.states).to eq(
        music: true, thecyberpulse: true, xeraen: true, vidz: true, schedule: true, codex: true, handbook: true,
        logs: true, code: true, timeline: true, wire: false, uplink: true, grid: false, tactical: false,
        feed: false, terminal: true
      )
    end

    it "keeps an artist's part independent of music" do
      described_class.set!(:music, false)
      expect(described_class.states).to include(music: false, thecyberpulse: true, xeraen: true)

      described_class.set!(:music, true)
      described_class.set!(:xeraen, false)
      expect(described_class.states).to include(music: true, thecyberpulse: true, xeraen: false)
    end

    it "lets a row override its default" do
      described_class.set!(:wire, true)
      described_class.set!(:music, false)

      expect(described_class.states).to include(wire: true, music: false, vidz: true)
    end

    it "closes tactical while the grid is closed, whatever its own switch says" do
      described_class.set!(:tactical, true)

      expect(described_class.own_states).to include(tactical: true, grid: false)
      expect(described_class.states).to include(tactical: false)

      described_class.set!(:grid, true)
      expect(described_class.states).to include(tactical: true, grid: true)
    end

    it "is one query" do
      queries = []
      callback = ->(*, payload) { queries << payload[:sql] unless payload[:name] == "SCHEMA" }
      ActiveSupport::Notifications.subscribed(callback, "sql.active_record") { described_class.states }

      expect(queries.size).to eq(1)
    end
  end

  describe ".for_artist" do
    it "lists the artist parts" do
      expect(described_class::ARTIST_KEYS).to eq(%i[thecyberpulse xeraen])
    end

    it "is the artist's own part, and music for every other artist" do
      expect(described_class.for_artist("thecyberpulse")).to eq(:thecyberpulse)
      expect(described_class.for_artist(:xeraen)).to eq(:xeraen)
      expect(described_class.for_artist("wavelength-zero")).to eq(:music)
    end

    it "does not read a slug that equals another part's key as that part" do
      expect(described_class.for_artist("code")).to eq(:music)
      expect(described_class.for_artist("feed")).to eq(:music)
    end
  end

  describe ".enabled?" do
    it "reads the part and raises on an unknown key" do
      expect(described_class.enabled?(:music)).to be(true)
      expect(described_class.enabled?("wire")).to be(false)
      expect { described_class.enabled?(:nope) }.to raise_error(KeyError)
    end
  end

  describe ".open_for?" do
    it "admits only admins while the part is closed" do
      expect(described_class.open_for?(:wire, nil)).to be(false)
      expect(described_class.open_for?(:wire, hackr)).to be(false)
      expect(described_class.open_for?(:wire, admin)).to be(true)
    end

    it "admits everyone while the part is open" do
      expect(described_class.open_for?(:music, nil)).to be(true)
      expect(described_class.open_for?(:music, hackr)).to be(true)
    end
  end

  describe ".set!" do
    it "creates the row, then updates it, with a version naming who flipped it" do
      PaperTrail.request(whodunnit: admin.id.to_s) do
        expect { described_class.set!(:wire, true) }.to change(described_class, :count).by(1)
        expect { described_class.set!(:wire, false) }.not_to change(described_class, :count)
      end

      part = described_class.find_by!(slug: "wire")
      expect(part.enabled).to be(false)
      expect(part.versions.map(&:event)).to eq(%w[create update])
      expect(part.versions.last.whodunnit).to eq(admin.id.to_s)
    end

    it "refuses a key that is not a part" do
      expect { described_class.set!(:nope, true) }.to raise_error(ActiveRecord::RecordInvalid)
    end
  end

  it "is addressed by its slug and titled from the registry" do
    described_class.set!(:grid, true)
    part = described_class.find_by!(slug: "grid")

    expect(part.to_param).to eq("grid")
    expect(part.title).to eq("THE PULSE GRID")
  end
end
