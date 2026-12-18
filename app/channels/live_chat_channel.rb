class LiveChatChannel < ApplicationCable::Channel
  # Thread-safe presence tracking (use Redis in production for multi-server)
  @@presence_counts = Hash.new(0)
  @@presence_mutex = Mutex.new
  # Subscriptions per hackr per channel (this process): the shell plus a
  # popout, or two tabs, share one GridUplinkPresence row, and only the
  # last unsubscribe removes it — otherwise the operatives roster would
  # drop the hackr until the other tab's next 60s touch.
  @@hackr_subscriptions = Hash.new(0)

  # Refresh presence TTL server-side while the WebSocket is alive — no client ping needed
  periodically every: 60.seconds do
    if @channel_slug && current_hackr
      chat_channel = ChatChannel.find_by(slug: @channel_slug)
      track_uplink_presence(chat_channel) if chat_channel
    end
  end

  def subscribed
    unless SitePart.open_for?(:uplink, current_hackr)
      reject
      return
    end

    @channel_slug = params[:chat_channel]

    # Validate channel exists and is accessible
    chat_channel = ChatChannel.find_by(slug: @channel_slug)

    unless chat_channel
      Rails.logger.warn "=== LiveChatChannel: Invalid channel '#{@channel_slug}' ==="
      reject
      return
    end

    # Check if user is blackedout
    if current_hackr && UserPunishment.blackedout?(current_hackr)
      Rails.logger.warn "=== LiveChatChannel: Blackouted user #{current_hackr.hackr_alias} attempted to connect ==="
      reject
      return
    end

    # Check channel viewability (allows anonymous read-only access for livestream channels)
    unless chat_channel.viewable_by?(current_hackr)
      Rails.logger.warn "=== LiveChatChannel: #{current_hackr&.hackr_alias || "Anonymous"} cannot view channel #{@channel_slug} ==="
      reject
      return
    end

    Rails.logger.info "=== LiveChatChannel: #{current_hackr&.hackr_alias || "Anonymous"} subscribed to #{@channel_slug} ==="

    stream_from chat_channel.stream_name

    # Send recent packets on join
    send_recent_packets(chat_channel)

    # Track presence (count + economy presence)
    update_presence_count(chat_channel, 1)
    track_uplink_presence(chat_channel)
    retain_presence(chat_channel)
  end

  def unsubscribed
    if @channel_slug
      chat_channel = ChatChannel.find_by(slug: @channel_slug)
      if chat_channel
        Rails.logger.info "=== LiveChatChannel: #{current_hackr&.hackr_alias || "Anonymous"} disconnected from #{@channel_slug} ==="
        update_presence_count(chat_channel, -1)
        remove_uplink_presence(chat_channel) if release_presence(chat_channel)
        Uplink::Typing.stop(chat_channel, current_hackr) if current_hackr
      end
    end
  end

  # Action-less inbound messages: none expected (relay/synthia subscribe
  # and read; presence is refreshed by the periodic callback).
  def receive(data)
  end

  # Typing indicator (Phase 2 item 8): the /uplink shell composer performs
  # `typing` (throttled) while its field has text and `stop_typing` on
  # send / blur / an emptied field; Uplink::Typing fans the channel's
  # composing aliases out on its own Turbo stream. Cosmetic, so the gate is
  # "could transmit" minus slow mode: a logged-in hackr the channel is
  # open to who is neither squelched nor blacked out. Anonymous viewers
  # (popout) and the dock never send.
  def typing(_data = {})
    with_typing_channel { |chat_channel| Uplink::Typing.touch(chat_channel, current_hackr) }
  end

  def stop_typing(_data = {})
    with_typing_channel { |chat_channel| Uplink::Typing.stop(chat_channel, current_hackr) }
  end

  private

  def with_typing_channel
    return unless current_hackr && @channel_slug

    chat_channel = ChatChannel.find_by(slug: @channel_slug)
    return unless chat_channel&.accessible_by?(current_hackr)
    return if UserPunishment.squelched?(current_hackr) || UserPunishment.blackedout?(current_hackr)

    yield chat_channel
  end

  def send_recent_packets(chat_channel)
    recent_packets = chat_channel.chat_messages
      .active
      .recent
      .limit(20)
      .includes(:grid_hackr)

    # Send in chronological order (oldest first)
    packets_data = recent_packets.reverse.map do |message|
      {
        id: message.id,
        content: message.content,
        created_at: message.created_at.iso8601,
        dropped: message.dropped,
        grid_hackr: {
          id: message.grid_hackr_id,
          hackr_alias: message.grid_hackr&.hackr_alias,
          role: message.grid_hackr&.role
        },
        hackr_stream_id: message.hackr_stream_id,
        source: message.source,
        reply_to_id: message.reply_to_id
      }
    end

    # Get current presence count
    presence_count = @@presence_mutex.synchronize { @@presence_counts[@channel_slug] }

    transmit({
      type: "initial_packets",
      packets: packets_data,
      channel: @channel_slug,
      presence_count: presence_count
    })
  end

  def track_uplink_presence(chat_channel)
    return unless current_hackr
    GridUplinkPresence.touch!(current_hackr, chat_channel)
    current_hackr.touch_activity!
  rescue => e
    Rails.logger.error "=== LiveChatChannel: Presence tracking error: #{e.message} ==="
  end

  def remove_uplink_presence(chat_channel)
    return unless current_hackr
    GridUplinkPresence.remove!(current_hackr, chat_channel)
  rescue => e
    Rails.logger.error "=== LiveChatChannel: Presence removal error: #{e.message} ==="
  end

  def presence_key(chat_channel)
    "#{chat_channel.slug}:#{current_hackr.id}"
  end

  def retain_presence(chat_channel)
    return unless current_hackr
    @@presence_mutex.synchronize { @@hackr_subscriptions[presence_key(chat_channel)] += 1 }
  end

  # true when this was the hackr's last subscription to the channel.
  def release_presence(chat_channel)
    return false unless current_hackr
    @@presence_mutex.synchronize do
      key = presence_key(chat_channel)
      remaining = [@@hackr_subscriptions[key] - 1, 0].max
      if remaining.zero?
        @@hackr_subscriptions.delete(key)
        true
      else
        @@hackr_subscriptions[key] = remaining
        false
      end
    end
  end

  def update_presence_count(chat_channel, delta)
    new_count = @@presence_mutex.synchronize do
      @@presence_counts[chat_channel.slug] = [@@presence_counts[chat_channel.slug] + delta, 0].max
      @@presence_counts[chat_channel.slug]
    end

    # Broadcast the actual count (not delta)
    ActionCable.server.broadcast(chat_channel.stream_name, {
      type: "presence_update",
      channel: chat_channel.slug,
      count: new_count
    })
  end
end
