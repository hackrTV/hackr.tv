# Server-rendered World Feed (Hotwire migration Phase 3) — ports
# WorldFeedPage.tsx. Initial render mirrors the channel's last-50
# hydration; live lines append via the Publisher's dual-publish.
class FeedController < ApplicationController
  INITIAL_EVENTS = 50

  def show
    @events = WorldEvent.order(created_at: :desc).limit(INITIAL_EVENTS).reverse
  end
end
