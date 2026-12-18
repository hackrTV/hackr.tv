class PulseWireChannel < ApplicationCable::Channel
  def subscribed
    # lib/terminal/realtime_subscriber.rb reads pulse_wire at the pubsub
    # layer, not through this channel, so the switch does not reach it.
    unless SitePart.open_for?(:wire, current_hackr)
      Rails.logger.warn "=== PulseWireChannel: Rejected subscribe (the WIRE is closed) ==="
      reject
      return
    end

    Rails.logger.info "=== PulseWireChannel: #{current_hackr&.hackr_alias || "Anonymous"} subscribed to the Wire ==="
    stream_from "pulse_wire"
  end

  def unsubscribed
    Rails.logger.info "=== PulseWireChannel: #{current_hackr&.hackr_alias || "Anonymous"} disconnected from the Wire ==="
  end

  def receive(data)
    # Handle incoming WebSocket messages (future use for optimistic updates, typing indicators, etc.)
  end
end
