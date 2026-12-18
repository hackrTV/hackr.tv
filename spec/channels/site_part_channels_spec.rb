require "rails_helper"

# Subscribe-time only: a flip does not drop sockets that are already
# streaming.
RSpec.describe "Site part channel gating", type: :channel do
  let(:room) { create(:grid_room) }
  let(:hackr) { create(:grid_hackr, current_room: room) }
  let(:admin) { create(:grid_hackr, :admin, current_room: room) }
  let!(:chat_channel) { create(:chat_channel, slug: "live", requires_livestream: false) }

  {
    PulseWireChannel => [:wire, {}],
    GridChannel => [:grid, {}],
    ZoneChannel => [:tactical, {}],
    WorldEventFeedChannel => [:feed, {}],
    LiveChatChannel => [:uplink, {chat_channel: "live"}]
  }.each do |channel, (part, params)|
    describe channel do
      before do
        SitePart.set!(:grid, true) if part == :tactical
      end

      # LiveChatChannel's presence refcounts are class-level; an open subscription leaks into the next example.
      after { subscription.unsubscribe_from_channel if channel == LiveChatChannel && subscription.confirmed? }

      it "rejects an operative while #{part} is closed" do
        SitePart.set!(part, false)
        stub_connection current_hackr: hackr
        subscribe(**params)
        expect(subscription).to be_rejected
      end

      it "confirms an admin while #{part} is closed" do
        SitePart.set!(part, false)
        stub_connection current_hackr: admin
        subscribe(**params)
        expect(subscription).to be_confirmed
      end

      it "confirms an operative while #{part} is open" do
        SitePart.set!(part, true)
        stub_connection current_hackr: hackr
        subscribe(**params)
        expect(subscription).to be_confirmed
      end
    end
  end

  describe PulseWireChannel do
    it "streams the WIRE to an anonymous viewer once it is open" do
      SitePart.set!(:wire, true)
      stub_connection current_hackr: nil
      subscribe
      expect(subscription).to be_confirmed
      expect(subscription).to have_stream_from("pulse_wire")
    end
  end

  describe ZoneChannel do
    it "rejects an operative while the grid closes tactical" do
      SitePart.set!(:tactical, true)
      stub_connection current_hackr: hackr
      subscribe
      expect(subscription).to be_rejected
    end
  end

  describe LiveChatChannel do
    it "rejects an anonymous viewer of a livestream channel while the uplink is closed" do
      create(:chat_channel, :livestream_only, slug: "stage")
      create(:hackr_stream, artist: create(:artist), is_live: true, live_url: "https://www.youtube.com/embed/x")
      stub_connection current_hackr: nil

      subscribe(chat_channel: "stage")
      expect(subscription).to be_confirmed
      subscription.unsubscribe_from_channel

      SitePart.set!(:uplink, false)
      subscribe(chat_channel: "stage")
      expect(subscription).to be_rejected
    end
  end
end
